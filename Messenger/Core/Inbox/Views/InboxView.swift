import SwiftUI

struct InboxView: View {
    @State private var showNewMessageView = false
    @StateObject var viewModel = InboxViewModel()
    @StateObject var viewModelActive = ActiveNowViewModel()

    @State private var selectedUser: User?
    @State private var showChat = false
    
    private var user: User? {
        return viewModel.currentUser
    }
    
    var body: some View {
        NavigationStack {
            List {
                VStack {
                    if !viewModelActive.users.isEmpty {
                        ActiveNowView()
                    }
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
                .padding(.vertical)
                .padding(.horizontal, 4)
                
                if viewModel.recentMessages.isEmpty {
                    VStack(spacing: 12) {
                        Text("У вас ще немає чатів.\nНатисніть кнопку, щоб створити свій перший чат.")
                            .font(.body)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)

                        Button(action: {
                            showNewMessageView.toggle()
                            selectedUser = nil
                        }) {
                            Text("Створити чат")
                                .font(.body)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 24)
                                .background(
                                    Color(red: 1.0, green: 0.27, blue: 0.33)
                                )
                                .cornerRadius(10)
                                .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(24)
                    .background(Color(.systemGray6))
                    .cornerRadius(20)
                    .padding(.horizontal)

                    .listRowSeparator(.hidden)
                }
                
                ForEach(viewModel.recentMessages) { message in
                    ZStack {
                        NavigationLink(value: message) {
                            EmptyView()
                        }.opacity(0.0)
                        
                        InboxRowView(message: message)
                    }
                }
            }
            .navigationTitle("Чати")
            .navigationBarTitleDisplayMode(.inline)
            .listStyle(PlainListStyle())
            
            .onChange(of: selectedUser) {_, newValue in
                showChat = newValue != nil
            }
            .navigationDestination(for: Message.self, destination: { message in
                if let user = message.user {
                    ChatView(user: user)
                }
            })
            .navigationDestination(for: Route.self, destination: { route in
                switch route {
                case .profile(let user):
                    ProfileView(user: user)
                case .chatView(let user):
                    ChatView(user: user)
                }
            })
            .navigationDestination(isPresented: $showChat, destination: {
                if let user = selectedUser {
                    ChatView(user: user)
                }
            })
            .fullScreenCover(isPresented: $showNewMessageView) {
                NewMessageView(selectedUser: $selectedUser)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if let user {
                        NavigationLink(value: Route.profile(user)) {
                            if let base64 = user.profileImageUrl, let data = Data(base64Encoded: base64),
                               let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 32, height: 32)
                                    .clipShape(Circle())
                            } else {
                                CircularProfileImageView(user: user, size: .xSmall)
                            }
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showNewMessageView.toggle()
                        selectedUser = nil
                    } label: {
                        Image(systemName: "square.and.pencil.circle.fill")
                            .resizable()
                            .frame(width: 32, height: 32)
                            .foregroundStyle(.black, Color(.systemGray5))
                        
                    }
                }
            }
        }
    }
}

#Preview {
    InboxView()
}
