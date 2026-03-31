import SwiftUI
import MapKit
import NukeUI

/// Fuar detay ekranı
struct FairDetailView: View {
    let fair: Fair
    
    @StateObject private var viewModel = FairDetailViewModel()
    @State private var showingShareSheet = false
    @State private var showingReminderSheet = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header image
                headerImage
                
                // Content
                VStack(alignment: .leading, spacing: 24) {
                    // Title & Actions
                    titleSection
                    
                    // Quick info
                    quickInfoSection
                    
                    // AI Summary
                    if let summary = viewModel.aiSummary {
                        aiSummarySection(summary)
                    }
                    
                    // Description
                    if let description = fair.description, !description.isEmpty {
                        descriptionSection(description)
                    }
                    
                    // Location
                    if fair.latitude != nil && fair.longitude != nil {
                        locationSection
                    }
                    
                    // Organizer info
                    if fair.organizerName != nil {
                        organizerSection
                    }
                    
                    // Action buttons
                    actionButtons
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 16) {
                    Button {
                        Task { await viewModel.toggleFavorite(fair.id) }
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .foregroundStyle(viewModel.isFavorite ? .red : .primary)
                    }
                    
                    Button {
                        showingShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
        .sheet(isPresented: $showingReminderSheet) {
            ReminderCreationSheet(
                fair: fair,
                onSave: { date in
                    Task { await viewModel.createReminder(fairId: fair.id, at: date) }
                }
            )
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(items: [shareText])
        }
        .task {
            await viewModel.loadDetails(for: fair)
        }
    }
    
    private var shareText: String {
        "\(fair.name)\n\(fair.formattedDateRange)\n\(fair.locationString)"
    }
    
    // MARK: - Header Image
    
    private var headerImage: some View {
        ZStack(alignment: .bottomLeading) {
            if let bannerUrl = fair.bannerUrl, let url = URL(string: bannerUrl) {
                LazyImage(url: url) { state in
                    if let image = state.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        placeholderGradient
                    }
                }
                .frame(height: 220)
                .clipped()
            } else {
                placeholderGradient
            }
            
            // Gradient overlay
            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )
            
            // Status badge
            if fair.isActive {
                HStack {
                    Circle()
                        .fill(.green)
                        .frame(width: 8, height: 8)
                    Text("Şu an aktif")
                        .font(.caption)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
                .padding()
            }
        }
        .frame(height: 220)
    }
    
    private var placeholderGradient: some View {
        LinearGradient(
            colors: [.accentColor.opacity(0.6), .accentColor],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .frame(height: 220)
        .overlay {
            Image(systemName: "building.2")
                .font(.system(size: 48))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
    
    // MARK: - Title Section
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Categories
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(fair.categories, id: \.self) { category in
                        Text(category)
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.accentColor.opacity(0.1))
                            .foregroundStyle(.accent)
                            .clipShape(Capsule())
                    }
                }
            }
            
            // Title
            Text(fair.name)
                .font(.title2)
                .fontWeight(.bold)
            
            // Verified badge
            if fair.isVerified {
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.blue)
                    Text("Doğrulanmış")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    // MARK: - Quick Info
    
    private var quickInfoSection: some View {
        VStack(spacing: 12) {
            HStack {
                InfoRow(icon: "calendar", title: "Tarih", value: fair.formattedDateRange)
                Spacer()
                if fair.isUpcoming {
                    Text("\(fair.daysUntilStart) gün kaldı")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.orange)
                }
            }
            
            Divider()
            
            InfoRow(icon: "mappin", title: "Konum", value: fair.locationString)
            
            if let venue = fair.venue {
                Divider()
                InfoRow(icon: "building.2", title: "Mekan", value: venue)
            }
            
            if let visitors = fair.expectedVisitors {
                Divider()
                InfoRow(icon: "person.2", title: "Beklenen Ziyaretçi", value: formatNumber(visitors))
            }
            
            if let exhibitors = fair.expectedExhibitors {
                Divider()
                InfoRow(icon: "storefront", title: "Katılımcı Firma", value: formatNumber(exhibitors))
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - AI Summary
    
    private func aiSummarySection(_ summary: AISummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("AI Özeti", systemImage: "sparkles")
                .font(.headline)
            
            Text(summary.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            if !summary.highlights.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Öne Çıkanlar")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    ForEach(summary.highlights, id: \.self) { highlight in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                                .font(.caption)
                            Text(highlight)
                                .font(.caption)
                        }
                    }
                }
            }
            
            if !summary.targetAudience.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Text("Hedef Kitle:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        ForEach(summary.targetAudience, id: \.self) { audience in
                            Text(audience)
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.secondary.opacity(0.1))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color.accentColor.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Description
    
    private func descriptionSection(_ description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hakkında")
                .font(.headline)
            
            Text(description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    
    // MARK: - Location
    
    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Konum")
                .font(.headline)
            
            if let lat = fair.latitude, let lng = fair.longitude {
                Map(coordinateRegion: .constant(MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: lat, longitude: lng),
                    span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                )), annotationItems: [fair]) { fair in
                    MapMarker(coordinate: CLLocationCoordinate2D(
                        latitude: fair.latitude!,
                        longitude: fair.longitude!
                    ), tint: .accentColor)
                }
                .frame(height: 180)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                
                if let address = fair.address {
                    Text(address)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Button {
                    openMaps()
                } label: {
                    Label("Haritada Aç", systemImage: "map")
                        .font(.subheadline)
                }
            }
        }
    }
    
    // MARK: - Organizer
    
    private var organizerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Organizatör")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                if let name = fair.organizerName {
                    InfoRow(icon: "building", title: "Firma", value: name)
                }
                
                if let email = fair.organizerEmail {
                    Divider()
                    Button {
                        if let url = URL(string: "mailto:\(email)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        InfoRow(icon: "envelope", title: "E-posta", value: email)
                    }
                    .buttonStyle(.plain)
                }
                
                if let phone = fair.organizerPhone {
                    Divider()
                    Button {
                        if let url = URL(string: "tel:\(phone)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        InfoRow(icon: "phone", title: "Telefon", value: phone)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            if let website = fair.website, let url = URL(string: website) {
                Link(destination: url) {
                    HStack {
                        Image(systemName: "globe")
                        Text("Web Sitesini Ziyaret Et")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            
            if let ticketUrl = fair.ticketUrl, let url = URL(string: ticketUrl) {
                Link(destination: url) {
                    HStack {
                        Image(systemName: "ticket")
                        Text("Bilet Al")
                            .fontWeight(.medium)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            
            Button {
                showingReminderSheet = true
            } label: {
                HStack {
                    Image(systemName: "bell")
                    Text("Hatırlatıcı Ekle")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    // MARK: - Helpers
    
    private func formatNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
    
    private func openMaps() {
        guard let lat = fair.latitude, let lng = fair.longitude else { return }
        let url = URL(string: "http://maps.apple.com/?ll=\(lat),\(lng)&q=\(fair.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")")!
        UIApplication.shared.open(url)
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
            }
        }
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - ViewModel
@MainActor
final class FairDetailViewModel: ObservableObject {
    @Published var isFavorite = false
    @Published var aiSummary: AISummary?
    @Published var isLoadingSummary = false
    
    func loadDetails(for fair: Fair) async {
        // Check favorite status
        do {
            isFavorite = try await FavoriteRepository.shared.isFavorite(fairId: fair.id)
        } catch {
            print("Check favorite error: \(error)")
        }
        
        // Load AI summary
        isLoadingSummary = true
        defer { isLoadingSummary = false }
        
        do {
            aiSummary = try await GeminiService.shared.generateSummary(fair: fair)
        } catch {
            print("Load AI summary error: \(error)")
        }
    }
    
    func toggleFavorite(_ fairId: UUID) async {
        do {
            isFavorite = try await FavoriteRepository.shared.toggleFavorite(fairId: fairId)
        } catch {
            print("Toggle favorite error: \(error)")
        }
    }
    
    func createReminder(fairId: UUID, at date: Date) async {
        do {
            _ = try await ReminderRepository.shared.createReminder(fairId: fairId, remindAt: date)
        } catch {
            print("Create reminder error: \(error)")
        }
    }
}

#Preview {
    NavigationStack {
        FairDetailView(fair: .sample)
    }
}
