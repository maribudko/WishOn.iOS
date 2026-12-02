//
//  AppRoutes.swift
//  PreviewHost
//
//  Same wiring as the app, so UI tests exercise the real screens.
//

import SwiftUI
import WOWishListsRootFeature
import WOToGiveFeature

extension WishListsRoutes {
    static let app = WishListsRoutes(
        toGiveCardDetails: { AnyView(ToGiveCardDetails()) }
    )
}
