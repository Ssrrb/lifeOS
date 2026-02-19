import CoreModels
import NotesInterop
import Testing

struct NotesSeedingTests {
    @Test
    func notesClientDeterministicSeeding() async throws {
        let seedTitle = "My Seeded Note"
        let seedBody = "This is a seeded note."
        let seed = [seedTitle: seedBody]
        
        let client = InMemoryNotesClient(seed: seed)
        
        // Construct the deterministic ID
        let expectedID = "seed-note-\(seedTitle)"
        let ref = NoteRef(id: expectedID, title: seedTitle)
        
        let fetchedNote = try await client.fetchNote(noteRef: ref)
        
        #expect(fetchedNote != nil, "Should be able to fetch seeded note using deterministic ID")
        #expect(fetchedNote?.ref.id == expectedID)
        #expect(fetchedNote?.body == seedBody)
    }
    
    @Test
    func notesClientSeedingPersistence() async throws {
        let seedTitle = "Persistent Note"
        let seedBody = "Body"
        let seed = [seedTitle: seedBody]
        
        let client1 = InMemoryNotesClient(seed: seed)
        let ref1 = NoteRef(id: "seed-note-\(seedTitle)", title: seedTitle)
        let note1 = try await client1.fetchNote(noteRef: ref1)
        
        let client2 = InMemoryNotesClient(seed: seed)
        let ref2 = NoteRef(id: "seed-note-\(seedTitle)", title: seedTitle)
        let note2 = try await client2.fetchNote(noteRef: ref2)
        
        #expect(note1?.ref.id == note2?.ref.id, "IDs should be identical across instances with same seed")
    }
}
