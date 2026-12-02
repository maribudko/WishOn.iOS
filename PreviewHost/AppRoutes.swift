//
//  AppRoutes.swift
//  PreviewHost
//
//  Same wiring as the app, so UI tests exercise the real screens.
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
