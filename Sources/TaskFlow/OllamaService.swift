import Foundation

struct AIProposedProject: Codable, Identifiable, Hashable, Sendable {
    var id: UUID = UUID()
    var name: String
    var colorHex: String
    var iconName: String
    var isSelected: Bool = true

    enum CodingKeys: String, CodingKey {
        case name, colorHex, iconName
    }
}

struct AIProposedTask: Codable, Identifiable, Hashable, Sendable {
    var id: UUID = UUID()
    var title: String
    var description: String
    var dueDateISO: String
    var priority: String
    var projectName: String
    var category: String
    var tags: [String]
    var hasMeetingLink: Bool
    var isSelected: Bool = true

    enum CodingKeys: String, CodingKey {
        case title, description, dueDateISO, priority, projectName, category, tags, hasMeetingLink
    }

    var parsedDate: Date {
        let formatters: [DateFormatter] = {
            let f1 = DateFormatter()
            f1.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            let f2 = DateFormatter()
            f2.dateFormat = "yyyy-MM-dd'T'HH:mm"
            let f3 = DateFormatter()
            f3.dateFormat = "yyyy-MM-dd HH:mm"
            let f4 = DateFormatter()
            f4.dateFormat = "yyyy-MM-dd"
            return [f1, f2, f3, f4]
        }()

        let iso = ISO8601DateFormatter()
        if let d = iso.date(from: dueDateISO) { return d }
        for formatter in formatters {
            if let d = formatter.date(from: dueDateISO) { return d }
        }
        return Date().addingTimeInterval(3600)
    }

    var parsedPriority: TaskPriority {
        switch priority.lowercased() {
        case "high": return .high
        case "low": return .low
        default: return .medium
        }
    }

    var parsedCategory: TaskCategory {
        switch category.lowercased() {
        case "courses": return .courses
        case "personal": return .personal
        default: return .coding
        }
    }
}

struct AIPlanResult: Codable, Sendable {
    var projects: [AIProposedProject]
    var tasks: [AIProposedTask]
}

enum OllamaError: LocalizedError {
    case serverNotRunning
    case noModelsInstalled
    case invalidResponse(String)

    var errorDescription: String? {
        switch self {
        case .serverNotRunning:
            return "Ollama sunucusuna bağlanılamadı (127.0.0.1:11434). Lütfen Ollama uygulamasını açın veya Terminal'de `ollama serve` çalıştırın."
        case .noModelsInstalled:
            return "Ollama'da yüklü model bulunamadı. Terminal'de örneğin `ollama pull qwen2.5:3b` komutunu çalıştırın."
        case .invalidResponse(let detail):
            return "Model yanıtı ayrıştırılamadı: \(detail)"
        }
    }
}

actor OllamaService {
    static let shared = OllamaService()
    private let baseURL = URL(string: "http://127.0.0.1:11434")!

    func fetchAvailableModels() async throws -> [String] {
        let url = baseURL.appendingPathComponent("api/tags")
        var request = URLRequest(url: url)
        request.timeoutInterval = 4

        let data: Data
        do {
            let (respData, _) = try await URLSession.shared.data(for: request)
            data = respData
        } catch {
            throw OllamaError.serverNotRunning
        }

        struct TagsResponse: Decodable {
            struct ModelInfo: Decodable { let name: String }
            let models: [ModelInfo]
        }

        let decoded = try JSONDecoder().decode(TagsResponse.self, from: data)
        let names = decoded.models.map(\.name)
        if names.isEmpty {
            throw OllamaError.noModelsInstalled
        }
        return names
    }

    func generatePlan(prompt: String, model: String, existingProjectNames: [String]) async throws -> AIPlanResult {
        let url = baseURL.appendingPathComponent("api/chat")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 90

        let nowFormatter = DateFormatter()
        nowFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss (EEEE)"
        let nowString = nowFormatter.string(from: Date())
        let existingList = existingProjectNames.joined(separator: ", ")

        let systemPrompt = """
        You are an intelligent academic & productivity planner for a Computer Engineering university student.
        Current local date and time: \(nowString).
        Existing courses/projects: [\(existingList)].

        Analyze the user's message (which may be in Turkish or English) and extract:
        1. New courses or software projects to add under "projects" (skip ones that already exist unless needed).
        2. Concrete, actionable tasks under "tasks" with realistic dates/times relative to the current date.

        Respond ONLY with valid JSON matching this exact schema:
        {
          "projects": [
            {
              "name": "Course or Project Name",
              "colorHex": "#C5E063",
              "iconName": "terminal.fill"
            }
          ],
          "tasks": [
            {
              "title": "Short clear task title",
              "description": "Helpful details or study steps",
              "dueDateISO": "yyyy-MM-dd'T'HH:mm:ss",
              "priority": "High" | "Medium" | "Low",
              "projectName": "Matching course or project name",
              "category": "Courses" | "Coding" | "Personal",
              "tags": ["Tag1", "Tag2"],
              "hasMeetingLink": false
            }
          ]
        }

        Allowed iconName values: "terminal.fill", "cpu", "chevron.left.forwardslash.chevron.right", "function", "book.closed.fill", "folder.fill".
        Allowed colorHex values: "#C5E063", "#A78BFA", "#3B82F6", "#FBBF24", "#F472B6", "#34D399".
        """

        let body: [String: Any] = [
            "model": model,
            "stream": false,
            "format": "json",
            "messages": [
                ["role": "system", "content": systemPrompt],
                ["role": "user", "content": prompt]
            ]
        ]

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let data: Data
        do {
            let (respData, _) = try await URLSession.shared.data(for: request)
            data = respData
        } catch {
            throw OllamaError.serverNotRunning
        }

        struct ChatResponse: Decodable {
            struct Message: Decodable { let content: String }
            let message: Message
        }

        let chatResp = try JSONDecoder().decode(ChatResponse.self, from: data)
        let cleaned = Self.extractJSON(from: chatResp.message.content)
        guard let jsonData = cleaned.data(using: .utf8) else {
            throw OllamaError.invalidResponse("Empty content")
        }

        do {
            return try JSONDecoder().decode(AIPlanResult.self, from: jsonData)
        } catch {
            throw OllamaError.invalidResponse(error.localizedDescription)
        }
    }

    private static func extractJSON(from raw: String) -> String {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("```") {
            if let firstNewline = text.firstIndex(of: "\n") {
                text = String(text[text.index(after: firstNewline)...])
            }
            if text.hasSuffix("```") {
                text = String(text.dropLast(3))
            }
        }
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
