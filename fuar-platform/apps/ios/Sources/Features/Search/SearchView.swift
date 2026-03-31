import SwiftUI

/// AI destekli arama ekranı
struct SearchView: View {
    @StateObject private var viewModel = SearchViewModel()
    @FocusState private var isSearchFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search bar
                searchBar
                
                // Content
                if viewModel.query.isEmpty {
                    recentAndSuggestions
                } else {
                    searchResults
                }
            }
            .navigationTitle("Ara")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Search Bar
    
    private var searchBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                
                TextField("Fuar ara veya soru sor...", text: $viewModel.query)
                    .focused($isSearchFocused)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit {
                        Task { await viewModel.search() }
                    }
                
                if !viewModel.query.isEmpty {
                    Button {
                        viewModel.clearSearch()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(12)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            if viewModel.isSearching {
                ProgressView()
            }
        }
        .padding()
    }
    
    // MARK: - Recent & Suggestions
    
    private var recentAndSuggestions: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // AI önerileri
                aiSuggestionsSection
                
                // Son aramalar
                if !viewModel.recentSearches.isEmpty {
                    recentSearchesSection
                }
                
                // Hızlı filtreler
                quickFiltersSection
            }
            .padding()
        }
    }
    
    private var aiSuggestionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("AI ile Ara", systemImage: "sparkles")
                .font(.headline)
            
            Text("Doğal dilde arama yapabilirsiniz:")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(viewModel.exampleQueries, id: \.self) { example in
                    Button {
                        viewModel.query = example
                        Task { await viewModel.search() }
                    } label: {
                        HStack {
                            Image(systemName: "text.bubble")
                                .foregroundStyle(.accent)
                            Text(example)
                                .font(.subheadline)
                        }
                        .padding(.vertical, 8)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(Color.accentColor.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Son Aramalar")
                    .font(.headline)
                
                Spacer()
                
                Button("Temizle") {
                    viewModel.clearRecentSearches()
                }
                .font(.subheadline)
            }
            
            ForEach(viewModel.recentSearches, id: \.self) { search in
                Button {
                    viewModel.query = search
                    Task { await viewModel.search() }
                } label: {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundStyle(.secondary)
                        Text(search)
                        Spacer()
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var quickFiltersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Hızlı Filtreler")
                .font(.headline)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                QuickFilterButton(
                    icon: "calendar.badge.clock",
                    title: "Bu Ay",
                    action: { viewModel.applyQuickFilter(.thisMonth) }
                )
                
                QuickFilterButton(
                    icon: "mappin.circle",
                    title: "Türkiye",
                    action: { viewModel.applyQuickFilter(.turkey) }
                )
                
                QuickFilterButton(
                    icon: "star.fill",
                    title: "Popüler",
                    action: { viewModel.applyQuickFilter(.popular) }
                )
                
                QuickFilterButton(
                    icon: "building.2",
                    title: "Teknoloji",
                    action: { viewModel.applyQuickFilter(.technology) }
                )
            }
        }
    }
    
    // MARK: - Search Results
    
    private var searchResults: some View {
        ScrollView {
            if viewModel.isSearching {
                VStack(spacing: 16) {
                    ForEach(0..<5, id: \.self) { _ in
                        FairCardSkeleton()
                    }
                }
                .padding()
            } else if let aiResponse = viewModel.aiResponse {
                aiResultsView(aiResponse)
            } else if viewModel.searchResults.isEmpty {
                EmptyStateView(
                    icon: "magnifyingglass",
                    title: "Sonuç bulunamadı",
                    message: "'\(viewModel.query)' için sonuç bulunamadı. Farklı anahtar kelimeler deneyin."
                )
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.searchResults) { fair in
                        NavigationLink(value: fair) {
                            FairCardCompact(fair: fair)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .navigationDestination(for: Fair.self) { fair in
            FairDetailView(fair: fair)
        }
    }
    
    private func aiResultsView(_ response: AISearchResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // AI yorumu
            VStack(alignment: .leading, spacing: 8) {
                Label("AI Yorumu", systemImage: "sparkles")
                    .font(.headline)
                
                Text(response.interpretation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.accentColor.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            
            // Öneriler
            if !response.suggestions.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Öneriler")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(response.suggestions, id: \.self) { suggestion in
                                Button {
                                    viewModel.query = suggestion
                                    Task { await viewModel.search() }
                                } label: {
                                    Text(suggestion)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color(.secondarySystemBackground))
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            
            // Sonuçlar
            if !viewModel.searchResults.isEmpty {
                Text("\(viewModel.searchResults.count) sonuç bulundu")
                    .font(.headline)
                
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.searchResults) { fair in
                        NavigationLink(value: fair) {
                            FairCardCompact(fair: fair)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding()
    }
}

// MARK: - Quick Filter Button
struct QuickFilterButton: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - ViewModel
@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published var searchResults: [Fair] = []
    @Published var aiResponse: AISearchResponse?
    @Published var isSearching = false
    @Published var recentSearches: [String] = []
    
    let exampleQueries = [
        "Almanya'da teknoloji fuarları",
        "Önümüzdeki ay Türkiye'de gıda fuarları",
        "Dubai'de lüks marka fuarları",
        "Otomotiv sektörü için en iyi fuarlar"
    ]
    
    enum QuickFilter {
        case thisMonth, turkey, popular, technology
    }
    
    init() {
        loadRecentSearches()
    }
    
    func search() async {
        guard !query.isEmpty else { return }
        
        isSearching = true
        defer { isSearching = false }
        
        // Son aramalara ekle
        addToRecentSearches(query)
        
        do {
            // AI ile doğal dil araması
            let response = try await GeminiService.shared.naturalLanguageSearch(query: query)
            aiResponse = response
            
            // Filtreleri uygula ve fuar ara
            searchResults = try await FairRepository.shared.getFairs(
                categories: response.filters.categories,
                countries: response.filters.countries,
                searchQuery: query
            )
        } catch {
            print("Search error: \(error)")
            // Fallback: Basit text search
            do {
                searchResults = try await FairRepository.shared.searchFairs(query: query)
                aiResponse = nil
            } catch {
                print("Fallback search error: \(error)")
            }
        }
    }
    
    func clearSearch() {
        query = ""
        searchResults = []
        aiResponse = nil
    }
    
    func applyQuickFilter(_ filter: QuickFilter) {
        switch filter {
        case .thisMonth:
            query = "Bu ay düzenlenen fuarlar"
        case .turkey:
            query = "Türkiye'deki fuarlar"
        case .popular:
            query = "En popüler fuarlar"
        case .technology:
            query = "Teknoloji fuarları"
        }
        
        Task { await search() }
    }
    
    // MARK: - Recent Searches
    
    private func loadRecentSearches() {
        recentSearches = UserDefaults.standard.stringArray(forKey: "recentSearches") ?? []
    }
    
    private func addToRecentSearches(_ query: String) {
        recentSearches.removeAll { $0 == query }
        recentSearches.insert(query, at: 0)
        recentSearches = Array(recentSearches.prefix(10))
        UserDefaults.standard.set(recentSearches, forKey: "recentSearches")
    }
    
    func clearRecentSearches() {
        recentSearches = []
        UserDefaults.standard.removeObject(forKey: "recentSearches")
    }
}

#Preview {
    SearchView()
}
