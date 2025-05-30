import Foundation
import FirebaseAuth
import FirebaseFirestore

class ActiveNowViewModel: ObservableObject {
    @Published var users = [User]()
    private var listener: ListenerRegistration?

    init() {
        Task { await listenToOnlineUsers() }
    }
    
    deinit {
        listener?.remove()
    }
    
    @MainActor
    private func listenToOnlineUsers() {
        guard let currentUid = Auth.auth().currentUser?.uid else { return }
        
        listener = Firestore.firestore()
            .collection("users")
            .whereField("isOnline", isEqualTo: true) // фільтруємо тільки онлайн
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                if let error = error {
                    print("❌ Помилка слухача онлайн користувачів: \(error.localizedDescription)")
                    return
                }
                guard let documents = snapshot?.documents else { return }
                
                let onlineUsers = documents.compactMap { document -> User? in
                    try? document.data(as: User.self)
                }
                
                DispatchQueue.main.async {
                    self.users = onlineUsers.filter { $0.id != currentUid }
                }
            }
    }
}
