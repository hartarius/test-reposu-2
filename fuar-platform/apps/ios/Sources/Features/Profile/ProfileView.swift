import SwiftUI

/// Profil ve ayarlar ekranı
struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                // Profil özeti
                profileHeaderSection
                
                // AI Önerileri
                if !viewModel.recommendations.isEmpty {
                    aiRecommendationsSection
                }
                
                // Tercihler
                preferencesSection
                
                // Bildirim ayarları
                notificationSettingsSection
                
                // Hesap
                accountSection
            }
            .navigationTitle("Profil")
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadProfile()
            }
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeaderSection: some View {
        Section {
            HStack(spacing: 16) {
                // Avatar
                Circle()
                    .fill(Color.accentColor.opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay {
                        Text(viewModel.profile?.initials ?? "?")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundStyle(.accent)
                    }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.profile?.displayName ?? "Kullanıcı")
                        .font(.headline)
                    
                    if let email = viewModel.profile?.email {
                        Text(email)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    // Profil tamamlama
                    HStack(spacing: 8) {
                        ProgressView(value: Double(viewModel.profile?.completionPercentage ?? 0) / 100)
                            .tint(.accent)
                        
                        Text("%\(viewModel.profile?.completionPercentage ?? 0)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
            }
            .padding(.vertical, 8)
        }
    }
    
    // MARK: - AI Recommendations
    
    private var aiRecommendationsSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 12) {
                Label("Size Özel Öneriler", systemImage: "sparkles")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(viewModel.recommendations) { rec in
                            RecommendationCard(recommendation: rec)
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        } header: {
            HStack {
                Text("AI Önerileri")
                Spacer()
                Button("Yenile") {
                    Task { await viewModel.loadRecommendations() }
                }
                .font(.caption)
            }
        }
    }
    
    // MARK: - Preferences
    
    private var preferencesSection: some View {
        Section("Tercihler") {
            NavigationLink {
                CategorySelectionView(
                    selectedCategories: viewModel.profile?.preferredCategories ?? [],
                    onSave: { categories in
                        Task { await viewModel.updateCategories(categories) }
                    }
                )
            } label: {
                HStack {
                    Label("Kategoriler", systemImage: "folder")
                    Spacer()
                    Text("\(viewModel.profile?.preferredCategories.count ?? 0) seçili")
                        .foregroundStyle(.secondary)
                }
            }
            
            NavigationLink {
                CountrySelectionView(
                    selectedCountries: viewModel.profile?.preferredCountries ?? [],
                    onSave: { countries in
                        Task { await viewModel.updateCountries(countries) }
                    }
                )
            } label: {
                HStack {
                    Label("Ülkeler", systemImage: "globe")
                    Spacer()
                    Text("\(viewModel.profile?.preferredCountries.count ?? 0) seçili")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    // MARK: - Notification Settings
    
    private var notificationSettingsSection: some View {
        Section("Bildirimler") {
            Toggle(isOn: $viewModel.notificationsEnabled) {
                Label("Bildirimleri Etkinleştir", systemImage: "bell")
            }
            .onChange(of: viewModel.notificationsEnabled) { _, newValue in
                Task { await viewModel.updateNotifications(enabled: newValue) }
            }
            
            if viewModel.notificationsEnabled {
                Picker(selection: $viewModel.reminderDaysBefore) {
                    Text("1 gün önce").tag(1)
                    Text("3 gün önce").tag(3)
                    Text("7 gün önce").tag(7)
                    Text("14 gün önce").tag(14)
                } label: {
                    Label("Varsayılan Hatırlatma", systemImage: "clock")
                }
                .onChange(of: viewModel.reminderDaysBefore) { _, newValue in
                    Task { await viewModel.updateReminderDays(newValue) }
                }
            }
        }
    }
    
    // MARK: - Account
    
    private var accountSection: some View {
        Section("Hesap") {
            Button {
                Task { await appState.signOut() }
            } label: {
                Label("Çıkış Yap", systemImage: "rectangle.portrait.and.arrow.right")
                    .foregroundStyle(.red)
            }
        }
    }
}

// MARK: - Recommendation Card
struct RecommendationCard: View {
    let recommendation: AIRecommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(.accent)
                
                Text("%\(Int(recommendation.score * 100)) Eşleşme")
                    .font(.caption)
                    .fontWeight(.medium)
            }
            
            Text(recommendation.reason)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .padding()
        .frame(width: 200)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Category Selection View
struct CategorySelectionView: View {
    let selectedCategories: [String]
    let onSave: ([String]) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selection: Set<String>
    @State private var categories: [Category] = []
    
    init(selectedCategories: [String], onSave: @escaping ([String]) -> Void) {
        self.selectedCategories = selectedCategories
        self.onSave = onSave
        _selection = State(initialValue: Set(selectedCategories))
    }
    
    var body: some View {
        List(categories, selection: $selection) { category in
            HStack {
                Image(systemName: category.symbolName)
                    .frame(width: 24)
                
                Text(category.name)
                
                Spacer()
                
                if selection.contains(category.name) {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.accent)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if selection.contains(category.name) {
                    selection.remove(category.name)
                } else {
                    selection.insert(category.name)
                }
            }
        }
        .environment(\.editMode, .constant(.active))
        .navigationTitle("Kategoriler")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Kaydet") {
                    onSave(Array(selection))
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
        .task {
            do {
                categories = try await ReferenceRepository.shared.getCategories()
            } catch {
                print("Load categories error: \(error)")
            }
        }
    }
}

// MARK: - Country Selection View
struct CountrySelectionView: View {
    let selectedCountries: [String]
    let onSave: ([String]) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var selection: Set<String>
    @State private var countries: [Country] = []
    
    init(selectedCountries: [String], onSave: @escaping ([String]) -> Void) {
        self.selectedCountries = selectedCountries
        self.onSave = onSave
        _selection = State(initialValue: Set(selectedCountries))
    }
    
    var body: some View {
        List(countries) { country in
            HStack {
                Text(country.flagEmoji)
                    .font(.title2)
                
                Text(country.displayName)
                
                Spacer()
                
                if selection.contains(country.code) {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.accent)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if selection.contains(country.code) {
                    selection.remove(country.code)
                } else {
                    selection.insert(country.code)
                }
            }
        }
        .navigationTitle("Ülkeler")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Kaydet") {
                    onSave(Array(selection))
                    dismiss()
                }
                .fontWeight(.semibold)
            }
        }
        .task {
            do {
                countries = try await ReferenceRepository.shared.getCountries()
            } catch {
                print("Load countries error: \(error)")
            }
        }
    }
}

// MARK: - ViewModel
@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var profile: Profile?
    @Published var recommendations: [AIRecommendation] = []
    @Published var notificationsEnabled = true
    @Published var reminderDaysBefore = 7
    @Published var isLoading = false
    
    func loadProfile() async {
        guard profile == nil else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            profile = try await ProfileRepository.shared.getCurrentProfile()
            notificationsEnabled = profile?.notificationsEnabled ?? true
            reminderDaysBefore = profile?.reminderDaysBefore ?? 7
            
            // AI önerilerini yükle
            await loadRecommendations()
        } catch {
            print("Load profile error: \(error)")
        }
    }
    
    func loadRecommendations() async {
        guard let profile = profile else { return }
        
        do {
            recommendations = try await GeminiService.shared.getRecommendations(
                categories: profile.preferredCategories,
                countries: profile.preferredCountries,
                limit: 5
            )
        } catch {
            print("Load recommendations error: \(error)")
        }
    }
    
    func refresh() async {
        profile = nil
        await loadProfile()
    }
    
    func updateCategories(_ categories: [String]) async {
        do {
            try await ProfileRepository.shared.updatePreferredCategories(categories)
            profile?.preferredCategories = categories
            await loadRecommendations()
        } catch {
            print("Update categories error: \(error)")
        }
    }
    
    func updateCountries(_ countries: [String]) async {
        do {
            try await ProfileRepository.shared.updatePreferredCountries(countries)
            profile?.preferredCountries = countries
            await loadRecommendations()
        } catch {
            print("Update countries error: \(error)")
        }
    }
    
    func updateNotifications(enabled: Bool) async {
        do {
            try await ProfileRepository.shared.updateNotificationSettings(
                enabled: enabled,
                daysBefore: reminderDaysBefore
            )
            profile?.notificationsEnabled = enabled
        } catch {
            print("Update notifications error: \(error)")
        }
    }
    
    func updateReminderDays(_ days: Int) async {
        do {
            try await ProfileRepository.shared.updateNotificationSettings(
                enabled: notificationsEnabled,
                daysBefore: days
            )
            profile?.reminderDaysBefore = days
        } catch {
            print("Update reminder days error: \(error)")
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AppState())
}
