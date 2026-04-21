import Foundation

public enum LocalModelProfile: String, CaseIterable, Identifiable, Sendable {
    case qwen25_3bInstructQ4
    case smolLM2_1_7bInstruct
    case bitnet_b158_2b4t_experimental

    public var id: Self { self }

    public var displayName: String {
        switch self {
        case .qwen25_3bInstructQ4:
            "Qwen2.5 3B Instruct 4-bit"
        case .smolLM2_1_7bInstruct:
            "SmolLM2 1.7B Instruct"
        case .bitnet_b158_2b4t_experimental:
            "BitNet b1.58 2B4T Experimental"
        }
    }

    public var backendLabel: String {
        switch self {
        case .qwen25_3bInstructQ4:
            "Primary"
        case .smolLM2_1_7bInstruct:
            "Fallback"
        case .bitnet_b158_2b4t_experimental:
            "Experimental"
        }
    }

    public var defaultContextWindow: Int {
        switch self {
        case .qwen25_3bInstructQ4:
            4096
        case .smolLM2_1_7bInstruct:
            3072
        case .bitnet_b158_2b4t_experimental:
            3072
        }
    }

    public var defaultMaxOutputTokens: Int {
        switch self {
        case .qwen25_3bInstructQ4:
            700
        case .smolLM2_1_7bInstruct:
            500
        case .bitnet_b158_2b4t_experimental:
            500
        }
    }

    public var preferredUse: String {
        switch self {
        case .qwen25_3bInstructQ4:
            "Default local writing model for resume review, cover letters, and rewrite quality."
        case .smolLM2_1_7bInstruct:
            "Low-memory fallback for summaries, extraction, and battery-saving mode."
        case .bitnet_b158_2b4t_experimental:
            "Efficiency experiment, not the default production experience."
        }
    }

    public func formatPrompt(system: String, user: String) -> String {
        switch self {
        case .qwen25_3bInstructQ4, .smolLM2_1_7bInstruct, .bitnet_b158_2b4t_experimental:
            return """
            <|im_start|>system
            \(system)
            <|im_end|>
            <|im_start|>user
            \(user)
            <|im_end|>
            <|im_start|>assistant
            """
        }
    }

    public var ollamaModelName: String {
        switch self {
        case .qwen25_3bInstructQ4:
            "qwen2.5:3b-instruct-q4_K_M"
        case .smolLM2_1_7bInstruct:
            "smollm2:1.7b-instruct-q4_K_M"
        case .bitnet_b158_2b4t_experimental:
            "bitnet-b1.58:2b4t"
        }
    }

    public static func alignmentPrompt(for roleTitle: String) -> String {
        let title = roleTitle.lowercased()
        
        // 1. Determine Archetype
        let isDefensive = title.contains("support") || title.contains("account manager") || title.contains("tam") || title.contains("reliability") || title.contains("ops")
        let isTranslation = title.contains("solutions") || title.contains("sales engineer") || title.contains("implementation") || title.contains("integration")
        let isOffensive = title.contains("product") || title.contains("growth") || title.contains("strategy") || title.contains("founder")

        // 2. Build Base Strategy
        var strategy = "Task: Identify 3 'Honest Technical Anchors' for the role of \(roleTitle).\n"
        strategy += "Rule: Do not force a narrative. If the fit is a pivot, identify 'Transferable DNA' (e.g., RCA skills applied to strategy).\n"
        
        if isDefensive {
            strategy += "Focus: Reliability, Scale, and Protecting Stakeholder Trust.\n"
        } else if isTranslation {
            strategy += "Focus: Technical Translation, Bridging Business Needs, and Feasibility.\n"
        } else if isOffensive {
            strategy += "Focus: Opportunity Discovery, User Value, and Strategic Vision.\n"
        } else {
            strategy += "Focus: Core Competencies and technical evidence.\n"
        }
        
        strategy += "Format: [Evidence Quote] -> [Hiring Manager Value]"
        return strategy
    }
}
