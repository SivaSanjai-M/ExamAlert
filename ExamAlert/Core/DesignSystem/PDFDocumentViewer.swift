import SwiftUI
import PDFKit
import UIKit

struct PDFDocumentSheet: View {
    let title: String
    let url: URL
    @Environment(\.dismiss) private var dismiss

    @State private var loadedDocument: PDFDocument?
    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Loading notification PDF…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                } else if let loadedDocument {
                    PDFKitRepresentable(document: loadedDocument)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    ExamAlertEmptyState(
                        systemImage: "doc.badge.exclamationmark",
                        title: "Unable to Display PDF",
                        message: errorMessage ?? "This link may open a web page rather than a direct PDF file.",
                        tint: .orange,
                        primaryActionTitle: "Open in Safari",
                        primaryAction: {
                            UIApplication.shared.open(url)
                        }
                    )
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: url) {
                        Image(systemName: "safari")
                    }
                    .accessibilityLabel("Open in Safari")
                }
            }
            .task {
                await loadPDF()
            }
        }
    }

    private func loadPDF() async {
        isLoading = true
        errorMessage = nil
        if url.isFileURL {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            if let doc = PDFDocument(url: url) {
                loadedDocument = doc
            } else {
                errorMessage = "The selected local file could not be read as a valid PDF."
            }
            isLoading = false
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                errorMessage = "The official server responded with HTTP \(http.statusCode)."
            } else if let doc = PDFDocument(data: data) {
                loadedDocument = doc
            } else {
                errorMessage = "The downloaded file is not a direct PDF notification. Open it in Safari to view the official portal."
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

private struct PDFKitRepresentable: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = document
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
    }
}
