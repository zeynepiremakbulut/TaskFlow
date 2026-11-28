import SwiftUI

struct AIPlannerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var store: TaskStore

    @State private var promptText = ""
    @State private var availableModels: [String] = []
    @State private var selectedModel = ""
    @State private var isLoadingModels = false
    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var planResult: AIPlanResult?

    private let isStaticPreview: Bool

    init(
        store: TaskStore,
        previewModel: String? = nil,
        previewPrompt: String = "",
        previewPlan: AIPlanResult? = nil
    ) {
        self.store = store
        self.isStaticPreview = previewModel != nil
        _promptText = State(initialValue: previewPrompt)
        _availableModels = State(initialValue: previewModel.map { [$0] } ?? [])
        _selectedModel = State(initialValue: previewModel ?? "")
        _planResult = State(initialValue: previewPlan)
    }

    private let examplePrompts = [
        "Bu dönem İşletim Sistemleri, Veri Yapıları ve Bilgisayar Ağları alıyorum. Yarın OS Lab teslimim var, Cuma Veri Yapıları quizine çalışmalıyım.",
        "Hafta sonu Full-Stack projemdeki authentication bugını çözüp unit testleri yazmam gerekiyor."
    ]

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
                        modelStatusBar
                        promptSection
                        if let errorMessage {
                            errorBanner(errorMessage)
                        }
                        if let planResult {
                            previewSection(planResult)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }

                bottomActionBar
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                    .padding(.top, 8)
            }
        }
        .frame(width: 580, height: 690)
        .preferredColorScheme(.dark)
        .task {
            if !isStaticPreview {
                await loadModels()
            }
        }
    }

    private var topBar: some View {
        HStack {
            CircleIconButton(icon: "xmark", isAccent: false, size: 38) {
                dismiss()
            }
            Spacer()
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(AppTheme.limeAccent)
                Text("AI Study & Task Planner")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
            }
            Spacer()
            CircleIconButton(icon: "arrow.clockwise", isAccent: false, size: 38) {
                Task { await loadModels() }
            }
        }
    }

    private var modelStatusBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Circle()
                    .fill(availableModels.isEmpty ? AppTheme.highRed : AppTheme.lowGreen)
                    .frame(width: 8, height: 8)
                Text(availableModels.isEmpty ? "Ollama Offline / No Model" : "Ollama Local")
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundStyle(AppTheme.textPrimary)
            }

            Spacer()

            if isLoadingModels {
                ProgressView()
                    .controlSize(.small)
            } else if !availableModels.isEmpty {
                Menu {
                    ForEach(availableModels, id: \.self) { model in
                        Button(model) { selectedModel = model }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "cpu")
                            .font(.system(size: 11))
                            .foregroundStyle(AppTheme.limeAccent)
                        Text(selectedModel)
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(AppTheme.textPrimary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.textSecondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(AppTheme.inputSurface)
                            .overlay(Capsule().stroke(AppTheme.cardBorder, lineWidth: 1))
                    )
                }
                .menuStyle(.borderlessButton)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AppTheme.cardWhite)
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
        )
    }

    private var promptSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Durumunu veya Derslerini Anlat")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.textPrimary)

            ZStack(alignment: .topLeading) {
                if promptText.isEmpty {
                    Text("Örn: Bu dönem İşletim Sistemleri ve Veri Yapıları alıyorum. Yarın lab teslimi, Cuma quiz var...")
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(AppTheme.textSecondary.opacity(0.65))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                }
                TextEditor(text: $promptText)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
            }
            .frame(height: 110)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(AppTheme.inputSurface)
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(examplePrompts.enumerated()), id: \.offset) { idx, sample in
                        Button {
                            promptText = sample
                        } label: {
                            Text("Örnek \(idx + 1)")
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundStyle(AppTheme.purpleTag)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(AppTheme.purpleTagBg))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Button {
                Task { await runGeneration() }
            } label: {
                HStack(spacing: 8) {
                    if isGenerating {
                        ProgressView().controlSize(.small)
                    } else {
                        Image(systemName: "sparkles")
                    }
                    Text(isGenerating ? "Ollama Planlıyor..." : "Plan Oluştur")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                }
                .foregroundStyle(AppTheme.textOnAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Capsule().fill(AppTheme.limeAccent))
            }
            .buttonStyle(.plain)
            .disabled(isGenerating || selectedModel.isEmpty || promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity((isGenerating || selectedModel.isEmpty || promptText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) ? 0.5 : 1)
        }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(AppTheme.highRed)
            Text(message)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(AppTheme.highRed)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(AppTheme.highRedBg)
        )
    }

    private func previewSection(_ result: AIPlanResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            if !result.projects.isEmpty {
                Text("Eklenecek Dersler / Projeler (\(result.projects.count))")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)

                ForEach(result.projects.indices, id: \.self) { idx in
                    let proj = result.projects[idx]
                    HStack(spacing: 10) {
                        Toggle("", isOn: Binding(
                            get: { planResult?.projects[idx].isSelected ?? true },
                            set: { planResult?.projects[idx].isSelected = $0 }
                        ))
                        .labelsHidden()
                        Image(systemName: proj.iconName)
                            .foregroundStyle(Color(hex: proj.colorHex))
                        Text(proj.name)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(AppTheme.textPrimary)
                        Spacer()
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppTheme.cardWhite)
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                    )
                }
            }

            if !result.tasks.isEmpty {
                Text("Eklenecek Görevler (\(result.tasks.count))")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textPrimary)

                ForEach(result.tasks.indices, id: \.self) { idx in
                    let task = result.tasks[idx]
                    HStack(alignment: .top, spacing: 10) {
                        Toggle("", isOn: Binding(
                            get: { planResult?.tasks[idx].isSelected ?? true },
                            set: { planResult?.tasks[idx].isSelected = $0 }
                        ))
                        .labelsHidden()
                        .padding(.top, 2)

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(task.title)
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(AppTheme.textPrimary)
                                Spacer()
                                Text(task.priority)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundStyle(AppTheme.priorityColor(task.parsedPriority))
                            }
                            if !task.description.isEmpty {
                                Text(task.description)
                                    .font(.system(size: 11, design: .rounded))
                                    .foregroundStyle(AppTheme.textSecondary)
                                    .lineLimit(2)
                            }
                            Text("\(task.projectName) • \(task.parsedDate.formatted(date: .abbreviated, time: .shortened))")
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundStyle(AppTheme.purpleTag)
                        }
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppTheme.cardWhite)
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppTheme.cardBorder, lineWidth: 1))
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var bottomActionBar: some View {
        if let planResult, (!planResult.projects.isEmpty || !planResult.tasks.isEmpty) {
            Button {
                applyPlan(planResult)
                dismiss()
            } label: {
                Text("Seçilenleri TaskFlow'a Ekle")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.textOnAccent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Capsule().fill(AppTheme.limeAccent))
            }
            .buttonStyle(.plain)
        }
    }

    private func loadModels() async {
        isLoadingModels = true
        errorMessage = nil
        do {
            let models = try await OllamaService.shared.fetchAvailableModels()
            availableModels = models
            if selectedModel.isEmpty || !models.contains(selectedModel) {
                selectedModel = models.first ?? ""
            }
        } catch {
            availableModels = []
            selectedModel = ""
            errorMessage = error.localizedDescription
        }
        isLoadingModels = false
    }

    private func runGeneration() async {
        isGenerating = true
        errorMessage = nil
        do {
            let existing = store.projects.map(\.name)
            let result = try await OllamaService.shared.generatePlan(
                prompt: promptText,
                model: selectedModel,
                existingProjectNames: existing
            )
            planResult = result
        } catch {
            errorMessage = error.localizedDescription
        }
        isGenerating = false
    }

    private func applyPlan(_ result: AIPlanResult) {
        for proj in result.projects where proj.isSelected {
            store.addProject(name: proj.name, colorHex: proj.colorHex, iconName: proj.iconName)
        }
        for item in result.tasks where item.isSelected {
            if !store.projects.contains(where: { $0.name.lowercased() == item.projectName.lowercased() }) {
                store.addProject(name: item.projectName)
            }
            let due = item.parsedDate
            let newTask = TaskItem(
                title: item.title,
                description: item.description,
                dueDate: due,
                endTime: due.addingTimeInterval(3600),
                priority: item.parsedPriority,
                status: .todo,
                projectName: item.projectName,
                category: item.parsedCategory,
                tags: item.tags,
                isStarred: false,
                hasMeetingLink: item.hasMeetingLink,
                collaboratorCount: 0
            )
            store.addTask(newTask)
        }
    }
}
