//
//  WishesCardView.swift
//  WONewWishListFeature
//

import SwiftUI
import UIKit
import WOResources
import WODesign
import WOCore

/// The card with the wishlist's wishes: count, rows, completion toggles.
struct WishesCardView: View {
    let wishes: [Wish]
    let listKind: WishListKind
    let isEditable: Bool
    let onToggleCompleted: (UUID) -> Void
    let onSelect: (Wish) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: AppPaddings.padding8) {
            Text(L10n.wishesCountLabel(wishes.count))
                .font(.title3.weight(.semibold))
                .foregroundColor(HomeGridPalette.title)
                .padding(.horizontal, AppPaddings.padding16)
                .padding(.top, AppPaddings.padding16)

            if wishes.isEmpty {
                Text(L10n.noWishesLabel)
                    .foregroundColor(HomeGridPalette.subtitle)
                    .padding(.horizontal, AppPaddings.padding16)
                    .padding(.bottom, AppPaddings.padding16)
            } else {
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Array(wishes.enumerated()), id: \.element.id) { index, wish in
                            if index > 0 {
                                Rectangle()
                                    .fill(HomeGridPalette.subtitle.opacity(AppOpacityLevels.homeGridTabDivider))
                                    .frame(height: AppDimensions.homeGridTabDividerHeight)
                                    .padding(.horizontal, AppPaddings.padding16)
                            }
                            wishEntry(wish)
                        }
                    }
                    .padding(.bottom, isEditable ? AppDimensions.fabSize : AppPaddings.padding16)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(HomeGridPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: AppRadiuses.radius12, style: .continuous))
        .shadow(
            color: AppShadows.homeGridCard.color,
            radius: AppShadows.homeGridCard.radius,
            x: AppShadows.homeGridCard.x,
            y: AppShadows.homeGridCard.y
        )
    }

    private func wishEntry(_ wish: Wish) -> some View {
        HStack(alignment: .center, spacing: 0) {
            if listKind == .list {
                completionToggle(wish)
            }
            Button {
                onSelect(wish)
            } label: {
                wishRow(wish)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, AppPaddings.padding10)
                    .padding(.trailing, AppPaddings.padding16)
                    .padding(.leading, AppPaddings.padding16)
            }
            .buttonStyle(RowHitButtonStyle())
        }
    }

    private func completionToggle(_ wish: Wish) -> some View {
        Button {
            onToggleCompleted(wish.id)
        } label: {
            Image(systemName: (wish.isCompleted ? SFSymbols.fillCircle : SFSymbols.circle).name)
                .font(.body)
                .foregroundColor(wish.isCompleted ? HomeGridPalette.accent : HomeGridPalette.icon)
                .frame(width: AppDimensions.iconLargeSize, height: AppDimensions.wishRowThumbnailSize)
                .padding(.leading, AppPaddings.padding16)
                .padding(.vertical, AppPaddings.padding10)
        }
        .buttonStyle(RowHitButtonStyle())
        .allowsHitTesting(isEditable)
        .accessibilityIdentifier(AccessibilityIdentifiers.wishCompletedToggle)
    }

    private func wishRow(_ wish: Wish) -> some View {
        let isDone = listKind == .list && wish.isCompleted
        return HStack(alignment: .center, spacing: AppPaddings.padding16) {
            wishThumbnail(wish)
            VStack(alignment: .leading, spacing: AppPaddings.padding5) {
                Text(wish.name)
                    .font(.body)
                    .foregroundColor(isDone ? HomeGridPalette.subtitle : HomeGridPalette.title)
                    .strikethrough(isDone, color: HomeGridPalette.subtitle)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                if let price = WishDisplay.price(for: wish) {
                    Text(price)
                        .font(.body.weight(.semibold))
                        .foregroundColor(isDone ? HomeGridPalette.subtitle : HomeGridPalette.title)
                        .strikethrough(isDone, color: HomeGridPalette.subtitle)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if WishDisplay.websiteURL(for: wish.link) != nil {
                Image(systemName: SFSymbols.link.name)
                    .font(.body.weight(.semibold))
                    .foregroundColor(HomeGridPalette.accent)
            }
        }
    }

    private func wishThumbnail(_ wish: Wish) -> some View {
        ZStack {
            HomeGridPalette.coverPlaceholder
            if let url = WishDisplay.websiteURL(for: wish.image) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        thumbnailPlaceholder
                    }
                }
            } else if let localURL = WishListImageStore.fileURL(for: wish.image),
                      let localImage = UIImage(contentsOfFile: localURL.path) {
                Image(uiImage: localImage)
                    .resizable()
                    .scaledToFill()
            } else {
                thumbnailPlaceholder
            }
        }
        .frame(width: AppDimensions.wishRowThumbnailSize, height: AppDimensions.wishRowThumbnailSize)
        .clipShape(RoundedRectangle(cornerRadius: AppRadiuses.radius10, style: .continuous))
    }

    private var thumbnailPlaceholder: some View {
        Image(asset: Asset.blankImage)
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .padding(AppPaddings.padding14)
            .foregroundColor(HomeGridPalette.accent)
    }
}

private struct RowHitButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .contentShape(Rectangle())
    }
}
