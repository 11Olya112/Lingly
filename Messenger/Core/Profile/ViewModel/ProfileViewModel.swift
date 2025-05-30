import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore

class ProfileViewModel: ObservableObject {
    @Published var selectedItem: PhotosPickerItem? {
        didSet { Task { await loadImage() } }
    }
    
    @Published var profileImage: Image?

    @MainActor
    func loadImage() async {
        guard let item = selectedItem else { return }
        do {
            if let imageData = try await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: imageData) {
                self.profileImage = Image(uiImage: uiImage)
                
                if let compressedData = uiImage.jpegData(compressionQuality: 0.2) {
                    await saveProfileImageToFirestore(data: compressedData)
                }
            }
        } catch {
            print("❌ Не вдалося завантажити зображення: \(error.localizedDescription)")
        }
    }

    
    @MainActor
    private func saveProfileImageToFirestore(data: Data) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let base64String = data.base64EncodedString()

        do {
            try await Firestore.firestore().collection("users").document(userId).updateData([
                "profileImageUrl": base64String
            ])
            
            Task {try await UserService.shared.fetchCurrentUser() }
            print("✅ Фото профілю збережено в Firestore")
        } catch {
            print("❌ Помилка збереження фото в Firestore: \(error.localizedDescription)")
        }
    }
}
