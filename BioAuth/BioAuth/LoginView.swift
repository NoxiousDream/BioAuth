import SwiftUI

struct LoginView: View {
    @ObservedObject var viewModel: AuthenticationViewModel
    @State private var showSettingsAlert = false
    
    var body: some View {
        ZStack {
            // Фон
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.2), Color.white]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Контент
            VStack(spacing: 32) {
                // Логотип
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.blue)
                    .padding(.bottom, 8)
                
                Text("SecureNotes")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding(.bottom, 4)
                
                Text("Ваши заметки защищены биометрией")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                // Кнопка аутентификации
                Button {
                    viewModel.authenticate()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: viewModel.isAuthenticating ? "hourglass" : "faceid")
                            .font(.headline)
                        Text(viewModel.isAuthenticating ? "Проверка..." : "Разблокировать")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: 280)
                    .padding(.vertical, 16)
                    .background(
                        viewModel.isAuthenticating ? Color.gray.opacity(0.3) : Color.blue
                    )
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .shadow(radius: 8)
                }
                .disabled(viewModel.isAuthenticating)
                .padding(.top, 8)
                
                // Сообщение об ошибке
                if let error = viewModel.authError {
                    Text(error.localizedDescription)
                        .font(.callout)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                        .padding(.top, 4)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
                
                // Подсказка для настройки биометрии
                if viewModel.authError == .notEnrolled {
                    Button("Настроить в «Настройках» → «Face ID и код»") {
                        showSettingsAlert = true
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                    .padding(.top, 4)
                    .alert("Перейти в Настройки", isPresented: $showSettingsAlert) {
                        Button("Открыть", role: .none) {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }
                        Button("Отмена", role: .cancel) { }
                    } message: {
                        Text("Включите Face ID или Touch ID для использования этого приложения")
                    }
                }
                
                Spacer()
            }
            .padding()
        }
        .alert("Ошибка аутентификации", isPresented: Binding(
            get: { viewModel.authError != nil && viewModel.authError != .notEnrolled },
            set: { _ in viewModel.authError = nil }
        )) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.authError?.localizedDescription ?? "Попробуйте снова")
        }
    }
}

// Для предпросмотра в Xcode
#Preview {
    LoginView(viewModel: AuthenticationViewModel())
}
