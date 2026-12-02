//
//  NewWishLIstModule.swift
//  WishOn
//
//  Created by Mari Budko on 06.06.2025.
//

import SwiftUI
import WOCore
import WODesign

public struct NewWishListModule: BaseSwiftUIModule {
    public let stateMachine: NewWishListStateMachine
    public let stateFactory: NewWishListStateFactory
    public let onSave: WishListSaveHandler
    
    public init(
        stateMachine: NewWishListStateMachine,
        stateFactory: NewWishListStateFactory,
        onSave: @escaping WishListSaveHandler
    ) {
        self.stateMachine = stateMachine
        self.stateFactory = stateFactory
        self.onSave = onSave
    }
    
    public func makeViewModel(
        existing: WishList? = nil,
        isEditable: Bool = true,
        kind: WishListKind = .wishlist
    ) -> NewWishListViewModel {
        NewWishListViewModel(
            stateMachine: stateMachine,
            stateFactory: stateFactory,
            onSave: onSave,
            existing: existing,
            isEditable: isEditable,
            kind: kind
        )
    }
    
    public func view() -> some View {
        NewWishlistView(viewModel: makeViewModel())
    }

    /// Screen for creating a list of the given kind.
    public func newListView(kind: WishListKind) -> some View {
        NewWishlistView(viewModel: makeViewModel(kind: kind))
    }

    /// Screen for an existing list, read-only when the current user can't edit it.
    public func listView(_ wishList: WishList) -> some View {
        NewWishlistView(viewModel: makeViewModel(existing: wishList, isEditable: NewWishListViewModel.canEdit(wishList)))
    }
}
