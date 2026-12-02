//
//  WishListsRoutes.swift
//  WOWishListsRootFeature
//

import SwiftUI

/// Screens of other features that the wishlists screen opens.
///
/// This feature doesn't import other features. The app, which knows all of
/// them, fills these in and passes them to `WishListsAssembly`.
public struct WishListsRoutes {
    /// Details of a gift card on the To Give tab.
    public let toGiveCardDetails: () -> AnyView

    public init(toGiveCardDetails: @escaping () -> AnyView) {
        self.toGiveCardDetails = toGiveCardDetails
    }
}

extension WishListsRoutes {
    /// Placeholder screens for SwiftUI previews of this feature.
    static let preview = WishListsRoutes(
        toGiveCardDetails: { AnyView(Text(verbatim: "To Give card details")) }
    )
}
