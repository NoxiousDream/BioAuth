import SwiftUI

struct MainView: View {
    @EnvironmentObject private var authViewModel: AuthenticationViewModel
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Пример контента
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white)
                        .frame(height: 200)
                        .overlay(
                            VStack(spacing: 12) {
                                Image(systemName: "note.text")
                                    .font(.system(size: 48))
                                    .foregroundColor(.blue)
                                Text("Личные заметки")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                Text("Все данные защищены шифрованием")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        )
                        .shadow(radius: 10)
                        .padding(.horizontal)
                    
                    // Список заметок (упрощённо)
                    VStack(alignment: .leading, spacing: 16) {
                        ForEach(0..<3) { index in
                            NoteRow(title: "Заметка \(index + 1)")
                        }
                    }
                    .padding(.horizontal)
                    
                    Spacer()
                    
                }
                .navigationTitle("SecureNotes")
                .navigationBarTitleDisplayMode(.large)
            }
        }
        .navigationViewStyle(.stack)
    }
}

// Вспомогательный компонент для заметки
private struct NoteRow: View {
    let title: String
    
    var body: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.15))
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: "doc.text")
                        .foregroundColor(.blue)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
            }
            
            Spacer()
            
            Image(systemName: "lock.fill")
                .foregroundColor(.green)
                .font(.caption)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}

#Preview {
    MainView()
        .environmentObject(AuthenticationViewModel())
}
