import Foundation
import NaturalLanguage

struct VectorEntry: Codable {
    let id: UUID
    let personaID: UUID
    let fileType: String
    let vector: [Double]
}

actor VectorClient {
    static let shared = VectorClient()
    
    private let embedding = NLEmbedding.wordEmbedding(for: .english)
    
    /// Generates a sentence-level embedding for the provided text.
    /// Since NLEmbedding is word-based by default, we aggregate word vectors 
    /// to create a document-level centroid.
    func generateEmbedding(for text: String) -> [Double]? {
        let tagger = NLTagger(tagSchemes: [.tokenType])
        tagger.string = text
        
        var totalVector = [Double]()
        var count = 0
        
        // Basic centroid approach for document embedding
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .tokenType, options: []) { _, range in
            let word = String(text[range])
            if let vector = embedding?.vector(for: word) {
                if totalVector.isEmpty {
                    totalVector = vector
                } else {
                    for i in 0..<vector.count {
                        totalVector[i] += vector[i]
                    }
                }
                count += 1
            }
            return true
        }
        
        guard count > 0 else { return nil }
        return totalVector.map { $0 / Double(count) }
    }
    
    /// Calculates the cosine similarity between two vectors.
    func similarity(_ v1: [Double], _ v2: [Double]) -> Double {
        guard v1.count == v2.count, v1.count > 0 else { return 0 }
        
        let dotProduct = zip(v1, v2).map(*).reduce(0, +)
        let magnitude1 = sqrt(v1.map { $0 * $0 }.reduce(0, +))
        let magnitude2 = sqrt(v2.map { $0 * $0 }.reduce(0, +))
        
        guard magnitude1 > 0, magnitude2 > 0 else { return 0 }
        return dotProduct / (magnitude1 * magnitude2)
    }
}
