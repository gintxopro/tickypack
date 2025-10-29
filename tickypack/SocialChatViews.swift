//
//  SocialChatViews.swift
//  tickypack
//
//  Created by LURLAB on 22/10/25.
//  Phase 1 - Chat y Feed comunitario
//

import SwiftUI

// MARK: - Chat Screen
struct ChatScreen: View {
    @Environment(\.dismiss) var dismiss
    let otherUser: UserSocialProfile
    let currentUserId: String
    
    @State private var messages: [ChatMessage] = []
    @State private var newMessageText: String = ""
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Messages list
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                ChatBubble(
                                    message: message,
                                    isFromCurrentUser: message.senderId == currentUserId
                                )
                                .id(message.id)
                            }
                        }
                        .padding()
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                Divider()
                
                // Input field
                HStack(spacing: 12) {
                    TextField("Escribe un mensaje…", text: $newMessageText)
                        .textFieldStyle(.plain)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.white.opacity(0.1))
                        )
                        .foregroundColor(.white)
                        .focused($isTextFieldFocused)
                    
                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 20))
                            .foregroundColor(newMessageText.isEmpty ? .gray : .blue)
                            .frame(width: 44, height: 44)
                            .background(
                                Circle()
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    .disabled(newMessageText.isEmpty)
                }
                .padding()
                .background(Color.black.opacity(0.3))
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle(otherUser.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Atrás")
                        }
                        .foregroundColor(.blue)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Circle()
                        .fill(Color.blue.opacity(0.3))
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.caption)
                                .foregroundColor(.white)
                        )
                }
            }
        }
        .onAppear {
            loadSampleMessages()
        }
    }
    
    private func sendMessage() {
        guard !newMessageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let message = ChatMessage(
            senderId: currentUserId,
            receiverId: otherUser.userId,
            text: newMessageText
        )
        
        withAnimation {
            messages.append(message)
        }
        
        newMessageText = ""
        print("📤 Mensaje enviado: \(message.text)")
    }
    
    private func loadSampleMessages() {
        messages = [
            ChatMessage(
                senderId: otherUser.userId,
                receiverId: currentUserId,
                text: "¡Hola! Vi que también estarás en Lisboa 😊",
                timestamp: Date().addingTimeInterval(-3600)
            ),
            ChatMessage(
                senderId: currentUserId,
                receiverId: otherUser.userId,
                text: "¡Sí! Llego el próximo lunes. ¿Qué días estarás tú?",
                timestamp: Date().addingTimeInterval(-3500)
            ),
            ChatMessage(
                senderId: otherUser.userId,
                receiverId: currentUserId,
                text: "Yo del 15 al 22. ¿Te gustaría tomar un café? ☕",
                timestamp: Date().addingTimeInterval(-3400)
            )
        ]
    }
}

// MARK: - Chat Bubble
struct ChatBubble: View {
    let message: ChatMessage
    let isFromCurrentUser: Bool
    
    var body: some View {
        HStack {
            if isFromCurrentUser {
                Spacer(minLength: 50)
            }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.body)
                    .foregroundColor(isFromCurrentUser ? .white : .white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                isFromCurrentUser
                                    ? LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                    : LinearGradient(
                                        colors: [Color.white.opacity(0.2), Color.white.opacity(0.15)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                            )
                    )
                
                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            if !isFromCurrentUser {
                Spacer(minLength: 50)
            }
        }
    }
}

// MARK: - Destination Feed Screen
struct DestinationFeedScreen: View {
    @Environment(\.dismiss) var dismiss
    let currentUser: UserSocialProfile
    let destination: String
    
    @State private var posts: [DestinationPost] = []
    @State private var newPostText: String = ""
    @State private var showingSuccess = false
    @FocusState private var isTextFieldFocused: Bool
    
    var characterCount: Int {
        newPostText.count
    }
    
    var isPostValid: Bool {
        characterCount > 0 && characterCount <= 140
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Post composer
                postComposer
                
                Divider()
                
                // Feed
                if posts.isEmpty {
                    emptyFeedState
                } else {
                    feedList
                }
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("Comunidad \(destination)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cerrar") {
                        dismiss()
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .onAppear {
            loadSamplePosts()
        }
    }
    
    private var postComposer: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.caption)
                            .foregroundColor(.white)
                    )
                
                VStack(spacing: 8) {
                    TextField("¿Qué pasa en \(destination)? (máx 140 caracteres)", text: $newPostText, axis: .vertical)
                        .textFieldStyle(.plain)
                        .foregroundColor(.white)
                        .lineLimit(3...5)
                        .focused($isTextFieldFocused)
                    
                    HStack {
                        Text("\(characterCount)/140")
                            .font(.caption)
                            .foregroundColor(characterCount > 140 ? .red : .gray)
                        
                        Spacer()
                        
                        Button(action: publishPost) {
                            HStack(spacing: 6) {
                                Image(systemName: "paperplane.fill")
                                Text("Publicar")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(isPostValid ? Color.blue : Color.gray.opacity(0.3))
                            )
                        }
                        .disabled(!isPostValid)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .overlay(
            Group {
                if showingSuccess {
                    SuccessOverlay()
                        .transition(.scale.combined(with: .opacity))
                }
            }
        )
    }
    
    private var feedList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(posts) { post in
                    PostCard(post: post)
                }
            }
            .padding()
        }
    }
    
    private var emptyFeedState: some View {
        VStack(spacing: 16) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Sé el primero en publicar")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Comparte consejos, recomendaciones o busca compañía")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func publishPost() {
        guard isPostValid else { return }
        
        let newPost = DestinationPost(
            authorId: currentUser.userId,
            authorName: currentUser.displayName,
            authorImageURL: currentUser.profileImageURL,
            destination: destination,
            text: newPostText
        )
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            posts.insert(newPost, at: 0)
            newPostText = ""
            showingSuccess = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showingSuccess = false
            }
        }
        
        isTextFieldFocused = false
        print("📝 Publicación creada: \(newPost.text)")
    }
    
    private func loadSamplePosts() {
        posts = [
            DestinationPost(
                authorId: "user_1",
                authorName: "Carlos Ruiz",
                authorImageURL: nil,
                destination: destination,
                text: "¿Alguien conoce un buen restaurante de bacalhau por Alfama? 🐟",
                timestamp: Date().addingTimeInterval(-7200),
                reactions: PostReactions(heart: 3, thumbsUp: 5, plane: 1)
            ),
            DestinationPost(
                authorId: "user_2",
                authorName: "Ana Torres",
                authorImageURL: nil,
                destination: destination,
                text: "El mirador de Santa Luzia al atardecer es una maravilla 🌅 ¡Totalmente recomendado!",
                timestamp: Date().addingTimeInterval(-14400),
                reactions: PostReactions(heart: 12, thumbsUp: 8, plane: 3)
            ),
            DestinationPost(
                authorId: "user_3",
                authorName: "Miguel Santos",
                authorImageURL: nil,
                destination: destination,
                text: "Mañana voy al Oceanario. ¿Alguien se apunta? 🐠",
                timestamp: Date().addingTimeInterval(-21600),
                reactions: PostReactions(heart: 2, thumbsUp: 4, plane: 2)
            )
        ]
    }
}

// MARK: - Post Card
struct PostCard: View {
    let post: DestinationPost
    @State private var localReactions: PostReactions
    
    init(post: DestinationPost) {
        self.post = post
        self._localReactions = State(initialValue: post.reactions)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Author info
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.green.opacity(0.3))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "person.fill")
                            .font(.caption)
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(post.authorName)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    
                    Text(post.timeAgo)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
            
            // Post text
            Text(post.text)
                .font(.body)
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
            
            // Reactions
            HStack(spacing: 16) {
                ReactionButton(
                    icon: "❤️",
                    count: localReactions.heart,
                    action: { localReactions.heart += 1 }
                )
                
                ReactionButton(
                    icon: "👍",
                    count: localReactions.thumbsUp,
                    action: { localReactions.thumbsUp += 1 }
                )
                
                ReactionButton(
                    icon: "✈️",
                    count: localReactions.plane,
                    action: { localReactions.plane += 1 }
                )
                
                Spacer()
                
                Text("\(localReactions.total) reacciones")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.08))
        )
    }
}

// MARK: - Reaction Button
struct ReactionButton: View {
    let icon: String
    let count: Int
    var action: () -> Void
    
    @State private var isAnimating = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                isAnimating = true
            }
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isAnimating = false
            }
        }) {
            HStack(spacing: 4) {
                Text(icon)
                    .font(.system(size: 16))
                    .scaleEffect(isAnimating ? 1.3 : 1.0)
                
                if count > 0 {
                    Text("\(count)")
                        .font(.caption)
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.1))
            )
        }
    }
}

// MARK: - Success Overlay
struct SuccessOverlay: View {
    var body: some View {
        VStack {
            Spacer()
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                Text("Publicado ✨")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            .padding()
            .background(
                Capsule()
                    .fill(Color.green.opacity(0.3))
                    .overlay(
                        Capsule()
                            .stroke(Color.green, lineWidth: 1)
                    )
            )
            .padding(.bottom, 20)
        }
    }
}

#Preview("Chat") {
    ChatScreen(
        otherUser: UserSocialProfile(
            userId: "user_1",
            displayName: "Carlos Ruiz",
            bio: "Fotógrafo viajero",
            dateOfBirth: Date(),
            languages: ["es"],
            travelStyle: .soloExplorer,
            travelInterests: [.photography],
            budgetPreference: .budget,
            groupSizePreference: .solo,
            accommodationPreference: .hostel,
            privacySettings: PrivacySettings()
        ),
        currentUserId: "current_user"
    )
}

#Preview("Feed") {
    DestinationFeedScreen(
        currentUser: UserSocialProfile(
            userId: "current_user",
            displayName: "María López",
            bio: "Viajera",
            dateOfBirth: Date(),
            languages: ["es"],
            travelStyle: .culturalImmersion,
            travelInterests: [.food],
            budgetPreference: .midRange,
            groupSizePreference: .smallGroup,
            accommodationPreference: .bnb,
            privacySettings: PrivacySettings()
        ),
        destination: "Lisboa"
    )
}
