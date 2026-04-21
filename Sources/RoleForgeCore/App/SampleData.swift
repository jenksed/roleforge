import Foundation

@MainActor
public enum SampleData {
    public static let productPersonaID = UUID()
    public static let opsPersonaID = UUID()

    public static let personas: [Persona] = [
        Persona(
            id: productPersonaID,
            name: "Product Strategist",
            headline: "Product leader for ambiguous, cross-functional work",
            summary: "Focuses on zero-to-one discovery, roadmap shaping, and executive communication.",
            keywords: ["product", "roadmap", "experimentation", "stakeholder", "strategy"],
            targetIndustries: ["B2B SaaS", "Health Tech"],
            targetSeniority: "Senior IC / Lead",
            bullets: [
                AchievementBullet(
                    text: "Led cross-functional launch planning for a new platform workflow and reduced time-to-value by 28%.",
                    tags: ["launch", "metrics", "roadmap"]
                ),
                AchievementBullet(
                    text: "Built quarterly prioritization process used by product, design, and GTM leadership.",
                    tags: ["ops", "leadership"]
                )
            ],
            resumeVersions: []
        ),
        Persona(
            id: opsPersonaID,
            name: "Program Operations Lead",
            headline: "Operator for process design, enablement, and scaled execution",
            summary: "Excels at turning messy goals into repeatable systems with measurable service levels.",
            keywords: ["operations", "program", "process", "enablement", "analytics"],
            targetIndustries: ["Marketplace", "Developer Tools"],
            targetSeniority: "Manager / Senior Manager",
            bullets: [
                AchievementBullet(
                    text: "Redesigned intake workflows across three functions and cut cycle time by 41%.",
                    tags: ["process", "cycle-time"]
                )
            ],
            resumeVersions: []
        )
    ]

    public static let applications: [ApplicationRecord] = [
        ApplicationRecord(
            company: "Northstar Health",
            title: "Senior Product Manager",
            link: "https://example.com/roles/spm",
            jobDescription: """
            Lead roadmap definition for clinician workflow products. Partner closely with design, engineering, and go-to-market teams. Strong analytical judgment, stakeholder communication, and experimentation experience required.
            """,
            notes: "Strong fit for the product persona. Needs tighter healthcare proof points.",
            status: .drafting,
            personaID: productPersonaID,
            extractedKeywords: ["analytical", "communication", "experimentation", "roadmap", "stakeholder"]
        ),
        ApplicationRecord(
            company: "Vector Cloud",
            title: "Program Manager, Operations",
            link: "https://example.com/roles/ops",
            jobDescription: """
            Own execution planning for cross-functional programs, define operating rhythms, and improve business process visibility through reporting. Experience in program management, operations, and stakeholder alignment is preferred.
            """,
            notes: "Could be a strong second-lane application.",
            status: .prospect,
            personaID: opsPersonaID,
            extractedKeywords: ["operations", "planning", "process", "program", "reporting"]
        )
    ]

    public static let templates: [WorkflowTemplate] = [
        WorkflowTemplate(
            kind: .coverLetter,
            name: "Product Narrative",
            summary: "Structured prompt for product-facing applications that need strategy, cross-functional influence, and roadmap credibility.",
            personaID: productPersonaID,
            roleLane: "Product",
            instructionText: """
            Lead with product judgment, roadmap ownership, and cross-functional execution. Keep the tone direct and evidence-based.
            """,
            defaults: TemplateDefaults(
                defaultPersonaID: productPersonaID,
                coverLetterTone: "Direct and strategic",
                notes: "Use when the role emphasizes product strategy and stakeholder influence."
            )
        ),
        WorkflowTemplate(
            kind: .resumeTailoring,
            name: "Operations Proof",
            summary: "Bias toward systems design, execution rhythm, and measurable process improvement evidence.",
            personaID: opsPersonaID,
            roleLane: "Operations",
            instructionText: """
            Prioritize bullets that show operational design, repeated execution, and measurable service-level improvement.
            """,
            defaults: TemplateDefaults(
                defaultPersonaID: opsPersonaID,
                notes: "Prefer metrics-heavy bullets with cross-functional coordination evidence."
            )
        ),
        WorkflowTemplate(
            kind: .applicationPack,
            name: "Default Product Pack",
            summary: "Reusable setup for product applications built around the Product Strategist persona.",
            personaID: productPersonaID,
            roleLane: "Product",
            instructionText: """
            Default product application package. Start from the Product Narrative template and bias toward roadmap and experimentation evidence.
            """,
            defaults: TemplateDefaults(
                defaultPersonaID: productPersonaID,
                coverLetterTone: "Confident and concrete",
                notes: "Good baseline pack for product roles unless the company needs a more domain-specific angle."
            )
        )
    ]
}
