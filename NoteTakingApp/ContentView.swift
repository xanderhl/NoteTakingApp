//
//  ContentView.swift
//  NoteTakingApp
//
//  Created by Xander Lollis on 2/12/26.
//

import SwiftUI

//Step 1
struct Note: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var content: String
    var isCompleted: Bool
}

//Step 2
class NotesViewModel: ObservableObject {
    //Persistent Storage
    @AppStorage("notesData") private var notesData: Data = Data()
    
    @Published var notes: [Note] = []
    
    
    func addNote(title: String, content: String){
        let newNote = Note(title: title, content: content, isCompleted: false)
        notes.append(newNote)
        saveNotes()
    }
    
    func updateNote(note: Note, title: String, content: String){
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index].title = title
            notes[index].content = content
            saveNotes()
        }
    }
    
    func toggleCompleted(note: Note){
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index].isCompleted.toggle()
            saveNotes()
        }
    }
    
    func deleteNote(at offsets: IndexSet){
        
        notes.remove(atOffsets: offsets)
        saveNotes()
        
    }
    
    func saveNotes(){
        do {
            let encoded = try JSONEncoder().encode(notes)
            notesData = encoded
        } catch {
            print("Failed to save: ", error)
        }
    }
    
    func loadNotes(){
        do {
            notes = try JSONDecoder().decode([Note].self, from: notesData)
        } catch {
            print("Failed to load: ", error)
        }
    }
}
    
    //NoteDetailView
    struct NoteDetailView: View {
        @ObservedObject var viewModel: NotesViewModel
        var note: Note
        
        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                Text(note.title)
                    .font(.largeTitle)
                    .strikethrough(note.isCompleted, color: .gray)
                
                Text(note.content)
                    .font(.body)
                    .strikethrough(note.isCompleted, color: .gray)
                
                Button {
                    viewModel.toggleCompleted(note: note)
                } label: {
                    Text(note.isCompleted ? "Mark Incomplete" : "Mark Complete")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(note.isCompleted ? Color.red : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(radius: 5)
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Details")
            .toolbarBackground(Color.blue.opacity(0.3), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .scrollContentBackground(.visible)
            
            //Edit Button
            .toolbar {
                NavigationLink {
                    AddEditNoteView(viewModel: viewModel, note: note)
                } label: {
                    Text("Edit")
                }
            }
        }
    }
    
    //AddEditNoteView
    struct AddEditNoteView: View {
        @ObservedObject var viewModel: NotesViewModel
        
        let backgroundGradient = LinearGradient(
            gradient: Gradient(colors: [.white, .blue]),
            startPoint: .top,
            endPoint: .bottom
            )
        
        var note: Note?
        
        @Environment(\.dismiss) private var dismiss
        
        @State private var title: String = ""
        @State private var content: String = ""
        
        var body: some View {
            Form {
                Section(header: Text("Title")) {
                    TextField("Enter Title", text: $title)
                        //.foregroundColor(Color.blue)
                }
                //.background(Color.teal.opacity(0.3))
                
                
                Section(header: Text("Content")) {
                    TextField("Enter Content", text: $content)
                        .frame(minHeight: 200)
                }
            }
            .navigationTitle(note == nil ? "Add Note" : "Edit Note")
            .toolbarBackground(Color.blue.opacity(0.3), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .scrollContentBackground(.visible)
            .background(backgroundGradient)
            
            
            
            .onAppear {
                if let note = note {
                    title = note.title
                    content = note.content
                }
            }
            
            .toolbar {
                Button("Save") {
                    if let existingNote = note {
                        viewModel.updateNote(note: existingNote, title: title, content: content)
                        
                    } else {
                        viewModel.addNote(title: title, content: content)
                    }
                    
                    dismiss()
                }
            }
        }
    }

struct ContentView: View {
    @StateObject private var viewModel = NotesViewModel()
    
    let backgroundGradient = LinearGradient(
        gradient: Gradient(colors: [.white, .blue]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    var body: some View {
        
        NavigationStack{
                List{
                    ForEach(viewModel.notes) { note in
                        NavigationLink {
                            NoteDetailView(viewModel: viewModel, note: note)
                        } label: {
                            VStack(alignment: .leading){
                                
                                Text(note.title)
                                    .font(.headline)
                                
                                Text(note.content)
                                    .font(.subheadline)
                            }
                        }
                    }
                    
                    .onDelete(perform: viewModel.deleteNote)
                }
                .navigationTitle("Notes")
                //.toolbarBackground(Color.blue.opacity(0.3), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
                .scrollContentBackground(.hidden)
                .background(backgroundGradient)
                
            
                
                .toolbar {
                    NavigationLink {
                        AddEditNoteView(viewModel: viewModel, note: nil)
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                
            }
        
    }
}
    




#Preview {
    ContentView()
}
