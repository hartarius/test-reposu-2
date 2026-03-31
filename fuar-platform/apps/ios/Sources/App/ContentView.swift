import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var selectedTab: Tab = .explore
    
    enum Tab: String, CaseIterable {
        case explore = "Keşfet"
        case search = "Ara"
        case favorites = "Favoriler"
        case profile = "Profil"
        
        var icon: String {
            switch self {
            case .explore: return "globe"
            case .search: return "magnifyingglass"
            case .favorites: return "heart.fill"
            case .profile: return "person.fill"
            }
        }
    }
    
    var body: some View {
        Group {
            if appState.isLoading {
                LoadingView()
            } else if appState.isAuthenticated {
                mainTabView
            } else {
                LoginView()
            }
        }
    }
    
    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            ExploreView()
                .tabItem {
                    Label(Tab.explore.rawValue, systemImage: Tab.explore.icon)
                }
                .tag(Tab.explore)
            
            SearchView()
                .tabItem {
                    Label(Tab.search.rawValue, systemImage: Tab.search.icon)
                }
                .tag(Tab.search)
            
            FavoritesView()
                .tabItem {
                    Label(Tab.favorites.rawValue, systemImage: Tab.favorites.icon)
                }
                .tag(Tab.favorites)
            
            ProfileView()
                .tabItem {
                    Label(Tab.profile.rawValue, systemImage: Tab.profile.icon)
                }
                .tag(Tab.profile)
        }
        .tint(.accentColor)
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Yükleniyor...")
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppState())
}
