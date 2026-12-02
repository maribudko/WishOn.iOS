//
//  WishListsRoutes.swift
//  WOWishListsRootFeature
//

import SwiftUI
import WOCore

/// Screens of other features that the wishlists screen opens.
///
/// This feature doesn't import other features. The app, which knows all of
/// them, fills these in and passes them to `WishListsAssembly`.
public struct WishListsRoutes {
    /// Saves a list and reports the result. The opened screen calls it when the user saves.
    public typealias SaveWishList = (WishList, @escaping (Error?) -> Void) -> Void

    /// Details of a gift card on the To Give tab.
    public let toGiveCardDetails: () -> AnyView
    /// Screen for creating a list of the given kind.
    public let newWishList: (WishListKind, @escaping SaveWishList) -> AnyView
    /// Screen for an existing list.
    public let wishList: (WishList, @escaping SaveWishList) -> AnyView

    public init(
        toGiveCardDetails: @escaping () -> AnyView,
        newWishList: @escaping (WishListKind, @escaping SaveWishList) -> AnyView,
        wishList: @escaping (WishList, @escaping SaveWishList) -> AnyView
    ) {
        self.toGiveCardDetails = toGiveCardDetails
        self.newWishList = newWishList
        self.wishList = wishList
    }
}

extension WishListsRoutes {
    /// Placeholder screens for SwiftUI previews of this feature.
    static let preview = WishListsRoutes(
        toGiveCardDetails: { AnyView(Text(verbatim: "To Give card details")) },
        newWishList: { _, _ in AnyView(Text(verbatim: "New list")) },
        wishList: { wishList, _ in AnyView(Text(wishList.name)) }
    )
}
