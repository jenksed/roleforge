import Foundation
import Observation

@MainActor
@Observable
final class PersonaStore {
    var personas: [Persona] {
        didSet { onChange?() }
    }

    var onChange: (() -> Void)?

    init(personas: [Persona]) {
        self.personas = personas
    }

    func addNew() -> UUID {
        let persona = Persona(
            name: "New Persona",
            headline: "Professional lane",
            summary: "",
            keywords: [],
            targetIndustries: [],
            targetSeniority: ""
        )
        personas.insert(persona, at: 0)
        return persona.id
    }

    func archive(id: UUID) {
        guard let index = personas.firstIndex(where: { $0.id == id }) else { return }
        personas[index].isArchived = true
    }

    func restore(id: UUID) {
        guard let index = personas.firstIndex(where: { $0.id == id }) else { return }
        personas[index].isArchived = false
    }

    func delete(id: UUID) {
        guard let index = personas.firstIndex(where: { $0.id == id }) else { return }
        let resumeVersions = personas[index].resumeVersions
        for resumeVersion in resumeVersions {
            AppPersistence.deleteResumeFile(resumeVersion, for: id)
        }
        personas.remove(at: index)
    }

    func importResume(from sourceURL: URL, for personaID: UUID, as fileType: ResumeVersion.FileType) throws {
        let imported = try AppPersistence.importResumeFile(from: sourceURL, for: personaID, as: fileType)
        try update(id: personaID) { persona in
            if let existing = persona.resumeVersions.first(where: { $0.fileType == fileType }) {
                AppPersistence.deleteResumeFile(existing, for: personaID)
                persona.resumeVersions.removeAll { $0.fileType == fileType }
            }
            persona.resumeVersions.append(imported)
            persona.resumeVersions.sort { $0.fileType.rawValue < $1.fileType.rawValue }
        }
    }

    func deleteResume(for personaID: UUID, fileType: ResumeVersion.FileType) {
        do {
            try update(id: personaID) { persona in
                guard let existing = persona.resumeVersions.first(where: { $0.fileType == fileType }) else { return }
                AppPersistence.deleteResumeFile(existing, for: personaID)
                persona.resumeVersions.removeAll { $0.fileType == fileType }
            }
        } catch {
            NSLog("RoleForge failed to delete resume metadata: %@", error.localizedDescription)
        }
    }

    func autoPopulate(id: UUID, using resume: ResumeVersion, aiWorkspace: AIWorkspace) async -> AppStore.PersonaSyncResult {
        guard let text = AppPersistence.extractedResumeText(for: resume, personaID: id) else {
            return .noResumeText
        }
        guard aiWorkspace.backend == .ollamaLocal else {
            return .backendUnavailable
        }
        do {
            let ollamaClient = OllamaAIClient()
            let extracted = try await ollamaClient.distillPersona(text: text)
            var didUpdate = false
            try update(id: id) { persona in
                if persona.name == "New Persona" || persona.name.isEmpty {
                    persona.name = extracted.name; didUpdate = true
                }
                if persona.headline == "Professional lane" || persona.headline.isEmpty {
                    persona.headline = extracted.headline; didUpdate = true
                }
                if persona.summary.isEmpty {
                    persona.summary = extracted.summary; didUpdate = true
                }
                if persona.keywords.isEmpty {
                    persona.keywords = extracted.keywords; didUpdate = true
                }
                if persona.targetIndustries.isEmpty {
                    persona.targetIndustries = extracted.targetIndustries; didUpdate = true
                }
                if persona.targetSeniority.isEmpty {
                    persona.targetSeniority = extracted.targetSeniority; didUpdate = true
                }
            }
            return didUpdate ? .updated : .noChanges
        } catch {
            NSLog("RoleForge failed to auto-populate persona: %@", error.localizedDescription)
            return .failed
        }
    }

    func name(for id: UUID?) -> String {
        guard let id, let persona = personas.first(where: { $0.id == id }) else { return "Unassigned" }
        return persona.name
    }

    func update(id: UUID, mutate: (inout Persona) throws -> Void) throws {
        guard let index = personas.firstIndex(where: { $0.id == id }) else {
            throw PersonaStoreError.notFound
        }
        var updated = personas
        try mutate(&updated[index])
        personas = updated
    }
}

private enum PersonaStoreError: Error {
    case notFound
}
