//
//  AppRoutes.swift
//  WishOn
//
//  The composition root: connects features that don't know about each other.
//

import SwiftUI
import WOWishListsRootFeature
import WOToGiveFeature

extension WishListsRoutes {
    static let app = WishListsRoutes(
        toGiveCardDetails: { AnyView(ToGiveCardDetails()) }
    )
}
