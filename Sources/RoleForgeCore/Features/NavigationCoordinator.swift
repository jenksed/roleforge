import Foundation
import Observation

@MainActor
@Observable
public final class NavigationCoordinator {
    public var selectedSection: AppSection
    public var selectedPersonaID: Persona.ID?
    public var selectedApplicationID: ApplicationRecord.ID?
    public var selectedAssetPersonaID: Persona.ID?
    public var selectedTemplateID: WorkflowTemplate.ID?
    public var activeLanePersonaID: UUID?

    public init(
        selectedSection: AppSection = .dashboard,
        selectedPersonaID: Persona.ID? = nil,
        selectedApplicationID: ApplicationRecord.ID? = nil,
        selectedAssetPersonaID: Persona.ID? = nil,
        selectedTemplateID: WorkflowTemplate.ID? = nil,
        activeLanePersonaID: UUID? = nil
    ) {
        self.selectedSection = selectedSection
        self.selectedPersonaID = selectedPersonaID
        self.selectedApplicationID = selectedApplicationID
        self.selectedAssetPersonaID = selectedAssetPersonaID
        self.selectedTemplateID = selectedTemplateID
        self.activeLanePersonaID = activeLanePersonaID
    }
}
