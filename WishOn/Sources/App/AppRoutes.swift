//
//  AppRoutes.swift
//  WishOn
//
//  The composition root: connects features that don't know about each other.
//

import SwiftUI
import DependencyInjection
import WOWishListsRootFeature
import WONewWishListFeature
import WOToGiveFeature

extension WishListsRoutes {
    static let app = WishListsRoutes(
        toGiveCardDetails: { AnyView(ToGiveCardDetails()) },
        newWishList: { kind, save in
            AnyView(newWishListModule(save).newListView(kind: kind))
        },
        wishList: { wishList, save in
            AnyView(newWishListModule(save).listView(wishList))
        }
    )

    private static func newWishListModule(_ save: @escaping SaveWishList) -> NewWishListModule {
        let onSave: WishListSaveHandler = save
        return AppAssembler.shared.resolver.resolve(NewWishListModule.self, argument: onSave)
    }
}
