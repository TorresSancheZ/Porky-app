import SwiftUI
import PhotosUI

/// Selector de foto del ticket: galería (PhotosPicker) o cámara.
struct ReceiptPicker: View {
    @Binding var imageData: Data?
    @State private var photoItem: PhotosPickerItem?
    @State private var showingCamera = false

    var body: some View {
        VStack(spacing: 8) {
            if let imageData, let uiImage = UIImage(data: imageData) {
                Image(uiImage: uiImage)
                    .resizable().scaledToFit()
                    .frame(maxHeight: 160)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                Button("Quitar foto", role: .destructive) { self.imageData = nil }
            } else {
                HStack {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Galería", systemImage: "photo")
                    }
                    Spacer()
                    Button { showingCamera = true } label: { Label("Cámara", systemImage: "camera") }
                }
            }
        }
        .onChange(of: photoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    imageData = data
                }
                // Reset para poder volver a elegir la misma foto tras quitarla.
                photoItem = nil
            }
        }
        .sheet(isPresented: $showingCamera) {
            CameraPicker(imageData: $imageData).ignoresSafeArea()
        }
    }
}

/// Envoltorio mínimo de UIImagePickerController para capturar con la cámara.
private struct CameraPicker: UIViewControllerRepresentable {
    @Binding var imageData: Data?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.imageData = image.jpegData(compressionQuality: 0.8)
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
