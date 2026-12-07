//
//  Constants.swift
//  PreviewHost
//
//  Created by Mari Budko on 30.07.2025.
//

import Foundation

struct Constants {
    static let loginScreen = "LOGIN_SCREEN"
    static let wishListRootScreen = "ROOT_SCREEN"
    static let newWishListScreen = "NEW_WISHLIST_SCREEN"
    static let addNewItemScreen = "ADD_NEW_ITEM_SCREEN"
    static let toGiveScreen = "TO_GIVE_SCREEN"
    /// With the root screen: start with no wishlists to show the empty state.
    static let emptyWishLists = "EMPTY_WISHLISTS"
    /// Realistic data for screenshots (photo covers of different shapes, long names):
    /// the root screen shows ShowcaseFakeWishListRepository, New Wishlist opens its first list.
    static let showcaseData = "SHOWCASE_DATA"
}
