import SwiftUI
import UserNotifications

struct ProfileView: View {
    @Bindable var store: TaskStore

    @State private var nameInput: String = ""
    @State private var roleInput: String = ""
    @State private var notificationsEnabled: Bool = true
    @State private var periodicRemindersEnabled: Bool = false
    @State private var reminderIntervalHours: Int = 2
    @State private var savedBanner = false
    @State private var testStatusMessage: String?
    @State private var permissionStatus: UNAuthorizationStatus = .notDetermined

    private var initials: String {
        let parts = store.profile.name.split(separator: " ")
        let letters = parts.prefix(2).compactMap { $0.first }
        return letters.isEmpty ? "ZN" : String(letters).uppercased()
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                Text("Profile & Preferences")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)

                HStack(alignment: .top, spacing: 20) {
                    VStack(spacing: 16) {
                        UserAvatarCircle(initials: initials, size: 84)
                        VStack(spacing: 4) {
                            Text(store.profile.name)
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)
                            Text(store.profile.role)
                                .font(.system(size: 12, weight: .medium, design: .monospaced))
                                .foregroundStyle(AppTheme.limeAccent)
                                .multilineTextAlignment(.center)
                        }

                        Divider().overlay(AppTheme.cardBorder)

                        HStack(spacing: 24) {
                            statColumn(value: "\(store.completedTaskCount)", label: "Completed")
                            statColumn(value: "\(store.pendingTaskCount)", label: "Pending")
                            statColumn(value: "\(store.completionPercentage)%", label: "Rate")
                        }
                    }
                    .padding(24)
                    .frame(width: 280)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppTheme.cardWhite)
                            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.25), radius: 14, x: 0, y: 6)
                    )

                    VStack(alignment: .leading, spacing: 18) {
                        Text("Student / Developer Profile")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Display Name")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                            TextField("Your name", text: $nameInput)
                                .textFieldStyle(.plain)
                                .font(.system(size: 14, design: .rounded))
                                .foregroundStyle(AppTheme.textPrimary)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(AppTheme.inputSurface)
                                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.cardBorder, lineWidth: 1))
                                )
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Department / Track")
                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.textSecondary)
                            TextField("Computer Engineering • 3rd Year", text: $roleInput)
                                .textFieldStyle(.plain)
                                .font(.system(size: 14, design: .monospaced))
                                .foregroundStyle(AppTheme.textPrimary)
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .fill(AppTheme.inputSurface)
                                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.cardBorder, lineWidth: 1))
                                )
                        }

                        Divider().overlay(AppTheme.cardBorder)

                        Text("Mac Notifications")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)

                        Toggle("Enable Deadline Notifications (15 min before)", isOn: $notificationsEnabled)
                            .toggleStyle(.switch)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)

                        if notificationsEnabled {
                            VStack(alignment: .leading, spacing: 10) {
                                Toggle("Periodic Study Check-ins (Ara Sıra Hatırlatma)", isOn: $periodicRemindersEnabled)
                                    .toggleStyle(.switch)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                                    .foregroundStyle(AppTheme.textPrimary)

                                IntervalSelectorView(hours: $reminderIntervalHours)
                                    .opacity(periodicRemindersEnabled ? 1.0 : 0.55)

                                HStack(spacing: 10) {
                                    Button {
                                        Task {
                                            let sent = await NotificationManager.shared.sendTestNotification(pendingCount: store.pendingTaskCount)
                                            permissionStatus = await NotificationManager.shared.getAuthorizationStatus()
                                            testStatusMessage = sent
                                                ? "Test bildirimi 2 saniye içinde gönderilecek!"
                                                : "Bildirim izni verilmedi — Sistem Ayarları'ndan açabilirsiniz."
                                        }
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: "bell.badge")
                                                .font(.system(size: 12))
                                            Text("Send Test Notification")
                                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                        }
                                        .foregroundStyle(AppTheme.purpleTag)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(AppTheme.purpleTagBg)
                                                .overlay(Capsule().stroke(AppTheme.purpleTag.opacity(0.5), lineWidth: 1))
                                        )
                                    }
                                    .buttonStyle(.plain)

                                    Button {
                                        NotificationManager.shared.openSystemNotificationSettings()
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(systemName: "gearshape")
                                                .font(.system(size: 12))
                                            Text("Sistem Ayarları > Bildirimler")
                                                .font(.system(size: 12, weight: .semibold, design: .rounded))
                                        }
                                        .foregroundStyle(AppTheme.textPrimary)
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            Capsule()
                                                .fill(AppTheme.cardWhite)
                                                .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }

                                if let testStatusMessage {
                                    Text(testStatusMessage)
                                        .font(.system(size: 11, design: .rounded))
                                        .foregroundStyle(AppTheme.textSecondary)
                                }

                                Text(permissionStatusText)
                                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                                    .foregroundStyle(permissionStatus == .authorized ? AppTheme.lowGreen : AppTheme.mediumAmber)
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(AppTheme.inputSurface.opacity(0.7))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                            )
                        }

                        HStack {
                            Button {
                                store.updateProfile(
                                    name: nameInput,
                                    role: roleInput,
                                    notificationsEnabled: notificationsEnabled,
                                    periodicRemindersEnabled: periodicRemindersEnabled,
                                    reminderIntervalHours: reminderIntervalHours
                                )
                                savedBanner = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    savedBanner = false
                                }
                            } label: {
                                Text("Save Changes")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(AppTheme.textOnAccent)
                                    .padding(.horizontal, 22)
                                    .padding(.vertical, 12)
                                    .background(Capsule().fill(AppTheme.limeAccent))
                            }
                            .buttonStyle(.plain)

                            if savedBanner {
                                Text("Saved!")
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundStyle(AppTheme.lowGreen)
                            }

                            Spacer()

                            Button("Reset Sample Data") {
                                store.resetToSampleData()
                                syncFields()
                            }
                            .buttonStyle(.plain)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.highRed)
                        }
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(AppTheme.cardWhite)
                            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.25), radius: 14, x: 0, y: 6)
                    )
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
        .onAppear(perform: syncFields)
        .task {
            permissionStatus = await NotificationManager.shared.getAuthorizationStatus()
        }
    }

    private var permissionStatusText: String {
        switch permissionStatus {
        case .authorized, .provisional:
            return "macOS İzin Durumu: İzin Verildi ✓"
        case .denied:
            return "macOS İzin Durumu: Kapalı (Sistem Ayarları > Bildirimler'den açın)"
        default:
            return "macOS İzin Durumu: Henüz İstenmedi"
        }
    }

    private func syncFields() {
        nameInput = store.profile.name
        roleInput = store.profile.role
        notificationsEnabled = store.profile.notificationsEnabled
        periodicRemindersEnabled = store.profile.periodicRemindersEnabled
        reminderIntervalHours = store.profile.reminderIntervalHours
    }

    private func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundStyle(AppTheme.textPrimary)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.textSecondary)
        }
    }
}
