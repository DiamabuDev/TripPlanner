//
//  DocumentsView.swift
//  TripPlanner
//
//  Created by Diana Maldonado on 2025-12-09.
//

import SwiftUI
import UniformTypeIdentifiers

struct DocumentsView: View {
    let trip: Trip
    @State private var documents: [TripDocument] = []
    @State private var showingDocumentPicker = false
    @State private var selectedDocumentType: DocumentType = .other

    var body: some View {
        NavigationStack {
            List {
                if documents.isEmpty {
                    ContentUnavailableView(
                        "No documents",
                        systemImage: "doc.fill",
                        description: Text("Add important documents for your trip")
                    )
                } else {
                    ForEach(documents) { document in
                        DocumentRow(document: document)
                    }
                    .onDelete(perform: deleteDocuments)
                }
            }
            .navigationTitle("Documents")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        ForEach(DocumentType.allCases, id: \.self) { type in
                            Button {
                                selectedDocumentType = type
                                showingDocumentPicker = true
                            } label: {
                                Label(type.rawValue, systemImage: type.icon)
                            }
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .fileImporter(
                isPresented: $showingDocumentPicker,
                allowedContentTypes: [.pdf, .image, .plainText],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
    }

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }

            if url.startAccessingSecurityScopedResource() {
                defer { url.stopAccessingSecurityScopedResource() }

                do {
                    let data = try Data(contentsOf: url)
                    let document = TripDocument(
                        tripID: trip.id,
                        name: url.lastPathComponent,
                        documentType: selectedDocumentType,
                        fileData: data,
                        fileURL: url
                    )
                    documents.append(document)
                } catch {
                    print("Error loading document: \(error)")
                }
            }
        case .failure(let error):
            print("Error selecting file: \(error)")
        }
    }

    private func deleteDocuments(at offsets: IndexSet) {
        documents.remove(atOffsets: offsets)
    }
}

struct DocumentRow: View {
    let document: TripDocument
    @State private var showingPreview = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: document.documentType.icon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(document.name)
                    .font(.headline)

                HStack {
                    Text(document.documentType.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if let size = document.fileSize {
                        Text("•")
                            .foregroundColor(.secondary)
                        Text(size)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            Button {
                showingPreview = true
            } label: {
                Image(systemName: "eye.fill")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 8)
        .sheet(isPresented: $showingPreview) {
            if let data = document.fileData {
                DocumentPreviewView(data: data, name: document.name)
            }
        }
    }
}

struct DocumentPreviewView: View {
    let data: Data
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack {
                if let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                } else {
                    Text("Preview not available")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle(name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    DocumentsView(trip: Trip(name: "Test", destination: "Test"))
}
