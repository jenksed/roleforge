import Foundation

extension AppStore {
    public var filteredPersonas: [Persona] {
        personas.filter { persona in
            let matchesArchive = showArchivedPersonas || !persona.isArchived
            guard !personaSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return matchesArchive
            }
            let q = personaSearchText.localizedLowercase
            let matchesSearch =
                persona.name.localizedLowercase.contains(q) ||
                persona.headline.localizedLowercase.contains(q) ||
                persona.summary.localizedLowercase.contains(q) ||
                persona.keywords.joined(separator: " ").localizedLowercase.contains(q) ||
                persona.targetIndustries.joined(separator: " ").localizedLowercase.contains(q) ||
                persona.resumeVersions.contains(where: {
                    $0.originalFileName.localizedLowercase.contains(q) ||
                    $0.fileType.title.localizedLowercase.contains(q)
                })
            return matchesArchive && matchesSearch
        }
    }

    public var filteredApplications: [ApplicationRecord] {
        applications.filter { application in
            let matchesArchive = showArchivedApplications || !application.isArchived

            let matchesSearch: Bool
            if applicationSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                matchesSearch = true
            } else {
                let q = applicationSearchText.localizedLowercase
                matchesSearch =
                    application.company.localizedLowercase.contains(q) ||
                    application.title.localizedLowercase.contains(q) ||
                    application.link.localizedLowercase.contains(q) ||
                    application.notes.localizedLowercase.contains(q) ||
                    application.jobDescription.localizedLowercase.contains(q) ||
                    personaName(for: application.personaID).localizedLowercase.contains(q)
            }

            let matchesStatus: Bool
            switch applicationStatusFilter {
            case .all: matchesStatus = true
            case .active: matchesStatus = application.status != .closed
            case .prospect: matchesStatus = application.status == .prospect
            case .drafting: matchesStatus = application.status == .drafting
            case .readyToApply: matchesStatus = application.status == .readyToApply
            case .applied: matchesStatus = application.status == .applied
            case .interview: matchesStatus = application.status == .interview
            case .offer: matchesStatus = application.status == .offer
            case .closed: matchesStatus = application.status == .closed
            }

            let matchesLane = activeLanePersonaID == nil || application.personaID == activeLanePersonaID
            return matchesArchive && matchesSearch && matchesStatus && matchesLane
        }
    }

    public var filteredTemplates: [WorkflowTemplate] {
        templates.filter { template in
            let matchesKind = templateKindFilter == nil || template.kind == templateKindFilter
            guard !templateSearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                return matchesKind
            }
            let q = templateSearchText.localizedLowercase
            let matchesSearch =
                template.name.localizedLowercase.contains(q) ||
                template.summary.localizedLowercase.contains(q) ||
                template.roleLane.localizedLowercase.contains(q) ||
                template.instructionText.localizedLowercase.contains(q) ||
                personaName(for: template.personaID).localizedLowercase.contains(q)
            return matchesKind && matchesSearch
        }
    }
}
