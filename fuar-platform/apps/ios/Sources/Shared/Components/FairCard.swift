import SwiftUI
import NukeUI

/// Fuar kartı bileşeni
struct FairCard: View {
    let fair: Fair
    let isFavorite: Bool
    let onFavoriteToggle: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Banner/Logo
            ZStack(alignment: .topTrailing) {
                if let bannerUrl = fair.bannerUrl, let url = URL(string: bannerUrl) {
                    LazyImage(url: url) { state in
                        if let image = state.image {
                            image
                                .resizable()
                                .aspectRatio(16/9, contentMode: .fill)
                        } else {
                            placeholderImage
                        }
                    }
                    .frame(height: 140)
                    .clipped()
                } else {
                    placeholderImage
                }
                
                // Favorite button
                Button(action: onFavoriteToggle) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isFavorite ? .red : .white)
                        .padding(8)
                        .background(.ultraThinMaterial, in: Circle())
                }
                .padding(8)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                // Categories
                if !fair.categories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(fair.categories.prefix(3), id: \.self) { category in
                                Text(category)
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.accentColor.opacity(0.1))
                                    .foregroundStyle(.accent)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                
                // Title
                Text(fair.name)
                    .font(.headline)
                    .lineLimit(2)
                
                // Date & Location
                HStack(spacing: 12) {
                    Label(fair.formattedDateRange, systemImage: "calendar")
                    
                    if !fair.locationString.isEmpty {
                        Label(fair.locationString, systemImage: "mappin")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                
                // Days until
                if fair.isUpcoming {
                    daysUntilBadge
                } else if fair.isActive {
                    activeBadge
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
    }
    
    private var placeholderImage: some View {
        Rectangle()
            .fill(Color.secondary.opacity(0.2))
            .frame(height: 140)
            .overlay {
                Image(systemName: "photo")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
            }
    }
    
    private var daysUntilBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "clock")
            Text("\(fair.daysUntilStart) gün kaldı")
        }
        .font(.caption)
        .fontWeight(.medium)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.orange.opacity(0.15))
        .foregroundStyle(.orange)
        .clipShape(Capsule())
    }
    
    private var activeBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(.green)
                .frame(width: 6, height: 6)
            Text("Şu an aktif")
        }
        .font(.caption)
        .fontWeight(.medium)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.green.opacity(0.15))
        .foregroundStyle(.green)
        .clipShape(Capsule())
    }
}

// MARK: - Compact Card
struct FairCardCompact: View {
    let fair: Fair
    
    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
            if let logoUrl = fair.logoUrl, let url = URL(string: logoUrl) {
                LazyImage(url: url) { state in
                    if let image = state.image {
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        thumbnailPlaceholder
                    }
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                thumbnailPlaceholder
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(fair.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(fair.formattedDateRange)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                if !fair.locationString.isEmpty {
                    Text(fair.locationString)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var thumbnailPlaceholder: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color.secondary.opacity(0.2))
            .frame(width: 60, height: 60)
            .overlay {
                Image(systemName: "building.2")
                    .foregroundStyle(.secondary)
            }
    }
}

#Preview("Fair Card") {
    FairCard(
        fair: .sample,
        isFavorite: false,
        onFavoriteToggle: {}
    )
    .padding()
}

#Preview("Compact Card") {
    FairCardCompact(fair: .sample)
        .padding()
}
