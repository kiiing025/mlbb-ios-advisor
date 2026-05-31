import SwiftUI
import PhotosUI
import Vision
import UIKit

struct ScreenshotImportView: View {
    @State private var selectedItem: PhotosPickerItem?
    @State private var detectedText: [String] = []
    @State private var isProcessing = false

    var body: some View {
        List {
            Section {
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    Label("Choose Screenshot", systemImage: "photo")
                }
                .onChange(of: selectedItem) { _, newItem in
                    Task { await process(newItem) }
                }
            }

            Section("Detected Text") {
                if isProcessing {
                    ProgressView("Reading screenshot")
                } else if detectedText.isEmpty {
                    Text("Choose a draft or item screenshot. You will confirm anything detected before it affects recommendations.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(detectedText, id: \.self) { line in
                        Text(line)
                    }
                }
            }
        }
        .navigationTitle("Import Screenshot")
    }

    private func process(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        await MainActor.run {
            isProcessing = true
            detectedText = []
        }

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let cgImage = image.cgImage else {
                await MainActor.run { isProcessing = false }
                return
            }

            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage)
            try handler.perform([request])

            let lines = request.results?.compactMap { $0.topCandidates(1).first?.string } ?? []
            await MainActor.run {
                detectedText = lines
                isProcessing = false
            }
        } catch {
            await MainActor.run {
                detectedText = ["OCR failed. Use quick hero/item buttons instead."]
                isProcessing = false
            }
        }
    }
}
