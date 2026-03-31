import SwiftUI

/// Ana keşfet ekranı
struct ExploreView: View {
    @StateObject private var viewModel = ExploreViewModel()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 24) {
                    // Kategoriler
                    categoriesSection
                    
                    // Yaklaşan fuarlar
                    if !viewModel.upcomingFairs.isEmpty {
                        upcomingSection
                    }
                    
                    // Tüm fuarlar
                    allFairsSection
                }
                .padding(.vertical)
            }
            .navigationTitle("Keşfet")
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadInitialData()
            }
        }
    }
    
    // MARK: - Sections
    
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Kategoriler")
                .font(.headline)
                .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(viewModel.categories) { category in
                        CategoryChip(
                            name: category.name,
                            isSelected: viewModel.selectedCategory?.id == category.id,
                            action: {
                                viewModel.selectCategory(category)
                            }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var upcomingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bu Hafta")
                    .font(.headline)
                
                Spacer()
                
                NavigationLink {
                    FairListView(title: "Bu Hafta", fairs: viewModel.upcomingFairs)
                } label: {
                    Text("Tümünü Gör")
                        .font(.subheadline)
                }
            }
            .padding(.horizontal)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.upcomingFairs) { fair in
                        NavigationLink(value: fair) {
                            FairCard(
                                fair: fair,
                                isFavorite: viewModel.isFavorite(fair.id),
                                onFavoriteToggle: {
                                    Task { await viewModel.toggleFavorite(fair.id) }
                                }
                            )
                            .frame(width: 280)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)
            }
        }
    }
    
    private var allFairsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(viewModel.selectedCategory?.name ?? "Tüm Fuarlar")
                    .font(.headline)
                
                Spacer()
                
                if viewModel.selectedCategory != nil {
                    Button("Temizle") {
                        viewModel.clearCategory()
                    }
                    .font(.subheadline)
                }
            }
            .padding(.horizontal)
            
            if viewModel.isLoading && viewModel.fairs.isEmpty {
                // Skeleton loading
                VStack(spacing: 16) {
                    ForEach(0..<3, id: \.self) { _ in
                        FairCardSkeleton()
                    }
                }
                .padding(.horizontal)
            } else if viewModel.fairs.isEmpty {
                EmptyStateView(
                    icon: "calendar.badge.exclamationmark",
                    title: "Fuar bulunamadı",
                    message: "Bu kategoride yaklaşan fuar bulunmuyor."
                )
            } else {
                LazyVStack(spacing: 16) {
                    ForEach(viewModel.fairs) { fair in
                        NavigationLink(value: fair) {
                            FairCard(
                                fair: fair,
                                isFavorite: viewModel.isFavorite(fair.id),
                                onFavoriteToggle: {
                                    Task { await viewModel.toggleFavorite(fair.id) }
                                }
                            )
                        }
                        .buttonStyle(.plain)
                    }
                    
                    // Pagination loader
                    if viewModel.hasMorePages {
                        ProgressView()
                            .padding()
                            .onAppear {
                                Task { await viewModel.loadMoreFairs() }
                            }
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationDestination(for: Fair.self) { fair in
            FairDetailView(fair: fair)
        }
    }
}

// MARK: - ViewModel
@MainActor
final class ExploreViewModel: ObservableObject {
    @Published var categories: [Category] = []
    @Published var upcomingFairs: [Fair] = []
    @Published var fairs: [Fair] = []
    @Published var selectedCategory: Category?
    @Published var isLoading = false
    @Published var hasMorePages = true
    @Published private var favoriteIds: Set<UUID> = []
    
    private var currentPage = 1
    private let pageSize = 20
    
    func loadInitialData() async {
        guard categories.isEmpty else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            async let categoriesTask = ReferenceRepository.shared.getPopularCategories(limit: 10)
            async let upcomingTask = FairRepository.shared.getUpcomingFairs(days: 7, limit: 5)
            async let fairsTask = FairRepository.shared.getFairs(page: 1, limit: pageSize)
            async let favoritesTask = loadFavoriteIds()
            
            let (cats, upcoming, allFairs, _) = try await (categoriesTask, upcomingTask, fairsTask, favoritesTask)
            
            categories = cats
            upcomingFairs = upcoming
            fairs = allFairs
            hasMorePages = allFairs.count >= pageSize
        } catch {
            print("Load error: \(error)")
        }
    }
    
    func refresh() async {
        currentPage = 1
        hasMorePages = true
        await loadInitialData()
    }
    
    func selectCategory(_ category: Category) {
        if selectedCategory?.id == category.id {
            clearCategory()
            return
        }
        
        selectedCategory = category
        currentPage = 1
        hasMorePages = true
        
        Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                fairs = try await FairRepository.shared.getFairsByCategory(category.name, limit: pageSize)
                hasMorePages = fairs.count >= pageSize
            } catch {
                print("Category filter error: \(error)")
            }
        }
    }
    
    func clearCategory() {
        selectedCategory = nil
        currentPage = 1
        hasMorePages = true
        
        Task {
            isLoading = true
            defer { isLoading = false }
            
            do {
                fairs = try await FairRepository.shared.getFairs(page: 1, limit: pageSize)
                hasMorePages = fairs.count >= pageSize
            } catch {
                print("Clear category error: \(error)")
            }
        }
    }
    
    func loadMoreFairs() async {
        guard !isLoading && hasMorePages else { return }
        
        currentPage += 1
        
        do {
            let newFairs: [Fair]
            if let category = selectedCategory {
                newFairs = try await FairRepository.shared.getFairsByCategory(
                    category.name,
                    limit: pageSize
                )
            } else {
                newFairs = try await FairRepository.shared.getFairs(
                    page: currentPage,
                    limit: pageSize
                )
            }
            
            fairs.append(contentsOf: newFairs)
            hasMorePages = newFairs.count >= pageSize
        } catch {
            print("Load more error: \(error)")
            currentPage -= 1
        }
    }
    
    func isFavorite(_ fairId: UUID) -> Bool {
        favoriteIds.contains(fairId)
    }
    
    func toggleFavorite(_ fairId: UUID) async {
        do {
            let isNowFavorite = try await FavoriteRepository.shared.toggleFavorite(fairId: fairId)
            if isNowFavorite {
                favoriteIds.insert(fairId)
            } else {
                favoriteIds.remove(fairId)
            }
        } catch {
            print("Toggle favorite error: \(error)")
        }
    }
    
    private func loadFavoriteIds() async {
        do {
            let favorites = try await FavoriteRepository.shared.getFavorites()
            favoriteIds = Set(favorites.map { $0.fairId })
        } catch {
            print("Load favorites error: \(error)")
        }
    }
}

// MARK: - Fair List View
struct FairListView: View {
    let title: String
    let fairs: [Fair]
    
    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(fairs) { fair in
                    NavigationLink(value: fair) {
                        FairCardCompact(fair: fair)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ExploreView()
}
