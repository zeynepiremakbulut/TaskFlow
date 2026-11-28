import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case projects = "Projects"
    case calendar = "Calendar"
    case profile = "Profile"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .home: return "house"
        case .projects: return "terminal"
        case .calendar: return "calendar"
        case .profile: return "person"
        }
    }
}

struct UserAvatarCircle: View {
    let initials: String
    var size: CGFloat = 42
    var colors: [Color] = [Color(hex: "#8D7BF6"), Color(hex: "#C5E063")]

    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
            Text(initials)
                .font(.system(size: size * 0.36, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.textOnAccent)
        }
        .frame(width: size, height: size)
        .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1.5))
    }
}

struct CollaboratorStack: View {
    let count: Int
    private let palette: [[Color]] = [
        [Color(hex: "#A78BFA"), Color(hex: "#6366F1")],
        [Color(hex: "#34D399"), Color(hex: "#059669")],
        [Color(hex: "#60A5FA"), Color(hex: "#3B82F6")]
    ]
    private let labels = ["AK", "EC", "BT"]

    var body: some View {
        if count > 0 {
            HStack(spacing: -8) {
                ForEach(0..<min(2, count), id: \.self) { index in
                    UserAvatarCircle(
                        initials: labels[index % labels.count],
                        size: 26,
                        colors: palette[index % palette.count]
                    )
                }
                if count > 2 {
                    ZStack {
                        Circle()
                            .fill(AppTheme.cardElevated)
                        Text("+\(count)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(AppTheme.textPrimary)
                    }
                    .frame(width: 26, height: 26)
                    .overlay(Circle().stroke(AppTheme.cardBorder, lineWidth: 1.5))
                }
            }
        }
    }
}

struct PriorityBadge: View {
    let priority: TaskPriority

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(AppTheme.priorityColor(priority))
                .frame(width: 6, height: 6)
            Text("\(priority.rawValue) Priority")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.priorityColor(priority))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(AppTheme.priorityBg(priority))
        )
    }
}

struct CircularProgressRing: View {
    let percentage: Int
    var size: CGFloat = 104
    var lineWidth: CGFloat = 11

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.1), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(percentage, 0), 100)) / 100.0)
                .stroke(
                    AppTheme.limeAccent,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: AppTheme.limeAccent.opacity(0.35), radius: 8, x: 0, y: 0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: percentage)

            Text("\(percentage)%")
                .font(.system(size: size * 0.22, weight: .bold, design: .monospaced))
                .foregroundStyle(AppTheme.textPrimary)
        }
        .frame(width: size, height: size)
    }
}

struct CircleIconButton: View {
    let icon: String
    var isAccent: Bool = false
    var size: CGFloat = 42
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isAccent ? AppTheme.textOnAccent : AppTheme.textPrimary)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(isAccent ? AppTheme.limeAccent : AppTheme.cardElevated)
                        .overlay(
                            Circle()
                                .stroke(isAccent ? Color.clear : AppTheme.cardBorder, lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 4)
                )
        }
        .buttonStyle(.plain)
    }
}

struct FloatingNavBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 8) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.8)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: isSelected && tab != .projects ? "\(tab.iconName).fill" : tab.iconName)
                            .font(.system(size: 15, weight: .medium))
                        Text(tab.rawValue)
                            .font(.system(size: 11, weight: isSelected ? .bold : .medium, design: .rounded))
                    }
                    .foregroundStyle(isSelected ? AppTheme.textOnAccent : AppTheme.textSecondary)
                    .frame(width: 88, height: 52)
                    .background(
                        Capsule()
                            .fill(isSelected ? AppTheme.limeAccent : Color.clear)
                    )
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(AppTheme.darkSurfaceSecondary.opacity(0.95))
                .shadow(color: Color.black.opacity(0.45), radius: 24, x: 0, y: 10)
        )
        .overlay(
            Capsule()
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

struct IntervalSelectorView: View {
    @Binding var hours: Int
    private let suggestedHours = [1, 2, 4, 6, 12]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text("Önerilen:")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)

                ForEach(suggestedHours, id: \.self) { h in
                    let isSel = hours == h
                    Button {
                        hours = h
                    } label: {
                        Text("\(h)sa")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundStyle(isSel ? AppTheme.textOnAccent : AppTheme.textPrimary)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(isSel ? AppTheme.limeAccent : AppTheme.cardWhite)
                                    .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack(spacing: 8) {
                Text("Özel (saat):")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)

                Button {
                    if hours > 1 { hours -= 1 }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(AppTheme.cardWhite))
                }
                .buttonStyle(.plain)

                TextField("", value: $hours, format: .number)
                    .textFieldStyle(.plain)
                    .multilineTextAlignment(.center)
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(AppTheme.limeAccent)
                    .frame(width: 38, height: 24)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(AppTheme.cardWhite)
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                    )
                    .onChange(of: hours) { _, newVal in
                        if newVal < 1 { hours = 1 }
                        if newVal > 168 { hours = 168 }
                    }

                Button {
                    if hours < 168 { hours += 1 }
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(AppTheme.textPrimary)
                        .frame(width: 24, height: 24)
                        .background(Circle().fill(AppTheme.cardWhite))
                }
                .buttonStyle(.plain)

                Text("saatte bir")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(AppTheme.textSecondary)
            }
        }
    }
}
