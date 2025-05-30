import Foundation
import FirebaseAuth
import FirebaseFirestore

class AuthService {
    @Published var userSession: FirebaseAuth.User?
    
    static let shared = AuthService()
    
    init() {
        self.userSession = Auth.auth().currentUser
        loadCurrentUserData()
        print("DEBUG: User session id is \(userSession?.uid)")
    }
    
    @MainActor
    func login(withEmail email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        self.userSession = result.user
        loadCurrentUserData()
        await updateOnlineStatus(isOnline: true)
    }
    
    @MainActor
    func createUser(withEmail email: String, password: String, fullname: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        self.userSession = result.user
        try await self.uploadUserData(email: email, fullname: fullname, id: result.user.uid)
        loadCurrentUserData()
    }

    func signOut() {
        Task {
            await updateOnlineStatus(isOnline: false)
            do {
                try Auth.auth().signOut()
                self.userSession = nil
                UserService.shared.currentUser = nil
            } catch {
                print("DEBUG: Failed to sign out with error \(error.localizedDescription)")
            }
        }
    }

    
    @MainActor
    func updateOnlineStatus(isOnline: Bool) async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        do {
            try await Firestore.firestore().collection("users").document(userId).updateData([
                "isOnline": isOnline
            ])
            print("✅ Оновлено isOnline = \(isOnline)")
        } catch {
            print("❌ Помилка оновлення статусу онлайн: \(error.localizedDescription)")
        }
    }
    
    private func uploadUserData(email: String, fullname: String, id: String) async throws {
        let user = User(fullname: fullname, email: email, profileImageUrl: nil, isOnline: true)
        guard let encodedUser = try? Firestore.Encoder().encode(user) else { return }
        try await Firestore.firestore().collection("users").document(id).setData(encodedUser)
    }
    
    private func loadCurrentUserData() {
        Task {try await UserService.shared.fetchCurrentUser() }
    }
}
