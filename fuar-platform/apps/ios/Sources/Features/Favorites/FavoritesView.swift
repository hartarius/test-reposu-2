import SwiftUI

/// Favoriler ekranı
struct FavoritesView: View {
    @StateObject private var viewModel = FavoritesViewModel()
    @State private var showingReminders = false
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.favorites.isEmpty {
                    loadingView
                } else if viewModel.favorites.isEmpty {
                    emptyView
                } else {
                    favoritesListView
                }
            }
            .navigationTitle("Favoriler")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingReminders = true
                    } label: {
                        Image(systemName: "bell.badge")
                    }
                }
            }
            .sheet(isPresented: $showingReminders) {
                RemindersSheet(viewModel: viewModel)
            }
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadFavorites()
            }
        }
    }
    
    private var loadingView: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(0..<5, id: \.self) { _ in
                    FairCardSkeleton()
                }
            }
            .padding()
        }
    }
    
    private var emptyView: some View {
        EmptyStateView(
            icon: "heart",
            title: "Henüz favori yok",
            message: "Beğendiğiniz fuarları favorilere ekleyerek takip edin.",
            actionTitle: "Keşfet",
            action: {
                // TODO: Switch to explore tab
            }
        )
    }
    
    private var favoritesListView: some View {
        List {
            ForEach(viewModel.favorites) { favorite in
                if let fair = favorite.fair {
                    NavigationLink(value: fair) {
                        FavoriteRow(favorite: favorite, fair: fair)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            Task { await viewModel.removeFavorite(favorite) }
                        } label: {
                            Label("Sil", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        Button {
                            viewModel.showReminderSheet(for: fair)
                        } label: {
                            Label("Hatırlatıcı", systemImage: "bell")
                        }
                        .tint(.orange)
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationDestination(for: Fair.self) { fair in
            FairDetailView(fair: fair)
        }
        .sheet(item: $viewModel.selectedFairForReminder) { fair in
            ReminderCreationSheet(
                fair: fair,
                onSave: { date in
                    Task { await viewModel.createReminder(for: fair, at: date) }
                }
            )
        }
    }
}

// MARK: - Favorite Row
struct FavoriteRow: View {
    let favorite: Favorite
    let fair: Fair
    
    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.accentColor.opacity(0.1))
                .frame(width: 50, height: 50)
                .overlay {
                    Image(systemName: "building.2")
                        .foregroundStyle(.accent)
                }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(fair.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(fair.formattedDateRange)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if fair.isUpcoming {
                    Text("\(fair.daysUntilStart) gün kaldı")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundStyle(.orange)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Reminders Sheet
struct RemindersSheet: View {
    @ObservedObject var viewModel: FavoritesViewModel
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.reminders.isEmpty {
                    EmptyStateView(
                        icon: "bell.slash",
                        title: "Hatırlatıcı yok",
                        message: "Favorilere eklediğiniz fuarlar için hatırlatıcı oluşturun."
                    )
                } else {
                    List {
                        ForEach(viewModel.reminders) { reminder in
                            ReminderRow(reminder: reminder)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        Task { await viewModel.deleteReminder(reminder) }
                                    } label: {
                                        Label("Sil", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Hatırlatıcılar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.loadReminders()
            }
        }
    }
}

// MARK: - Reminder Row
struct ReminderRow: View {
    let reminder: Reminder
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: reminder.isSent ? "bell.fill" : "bell")
                .foregroundStyle(reminder.isSent ? .secondary : .orange)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.fair?.name ?? "Fuar")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(reminder.formattedRemindAt)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if reminder.isSent {
                Text("Gönderildi")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Reminder Creation Sheet
struct ReminderCreationSheet: View {
    let fair: Fair
    let onSave: (Date) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate: Date
    @State private var daysBefore = 7
    
    init(fair: Fair, onSave: @escaping (Date) -> Void) {
        self.fair = fair
        self.onSave = onSave
        _selectedDate = State(initialValue: Calendar.current.date(byAdding: .day, value: -7, to: fair.startDate) ?? fair.startDate)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(fair.name)
                        .font(.headline)
                    
                    Text("Başlangıç: \(fair.formattedDateRange)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                
                Section("Ne zaman hatırlatılsın?") {
                    Picker("Gün önce", selection: $daysBefore) {
                        Text("1 gün önce").tag(1)
                        Text("3 gün önce").tag(3)
                        Text("7 gün önce").tag(7)
                        Text("14 gün önce").tag(14)
                        Text("30 gün önce").tag(30)
                    }
                    .pickerStyle(.wheel)
                    .onChange(of: daysBefore) { _, newValue in
                        selectedDate = Calendar.current.date(byAdding: .day, value: -newValue, to: fair.startDate) ?? fair.startDate
                    }
                }
                
                Section {
                    HStack {
                        Text("Hatırlatma tarihi")
                        Spacer()
                        Text(selectedDate, style: .date)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Hatırlatıcı Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("İptal") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kaydet") {
                        onSave(selectedDate)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - ViewModel
@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published var favorites: [Favorite] = []
    @Published var reminders: [Reminder] = []
    @Published var isLoading = false
    @Published var selectedFairForReminder: Fair?
    
    func loadFavorites() async {
        guard favorites.isEmpty else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            favorites = try await FavoriteRepository.shared.getFavorites()
        } catch {
            print("Load favorites error: \(error)")
        }
    }
    
    func loadReminders() async {
        do {
            reminders = try await ReminderRepository.shared.getReminders()
        } catch {
            print("Load reminders error: \(error)")
        }
    }
    
    func refresh() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            favorites = try await FavoriteRepository.shared.getFavorites()
            reminders = try await ReminderRepository.shared.getReminders()
        } catch {
            print("Refresh error: \(error)")
        }
    }
    
    func removeFavorite(_ favorite: Favorite) async {
        do {
            try await FavoriteRepository.shared.removeFavorite(id: favorite.id)
            favorites.removeAll { $0.id == favorite.id }
        } catch {
            print("Remove favorite error: \(error)")
        }
    }
    
    func showReminderSheet(for fair: Fair) {
        selectedFairForReminder = fair
    }
    
    func createReminder(for fair: Fair, at date: Date) async {
        do {
            let reminder = try await ReminderRepository.shared.createReminder(fairId: fair.id, remindAt: date)
            reminders.append(reminder)
        } catch {
            print("Create reminder error: \(error)")
        }
    }
    
    func deleteReminder(_ reminder: Reminder) async {
        do {
            try await ReminderRepository.shared.deleteReminder(id: reminder.id)
            reminders.removeAll { $0.id == reminder.id }
        } catch {
            print("Delete reminder error: \(error)")
        }
    }
}

// Make Fair identifiable for sheet
extension Fair: Identifiable {}

#Preview {
    FavoritesView()
}
