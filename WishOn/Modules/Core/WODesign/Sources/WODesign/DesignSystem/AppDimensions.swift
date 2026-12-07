//
//  AppSDimensions.swift
//  WishOn
//
//  Created by Mari Budko on 12.04.2025.
//

import SwiftUI

public struct AppDimensions {
    public static let tinyIConSize: CGFloat = 10
    public static let iconSize: CGFloat = 24
    public static let textFieldHeight: CGFloat = 30
    public static let iconLargeSize: CGFloat = 32
    public static let wishCardImageSize: CGFloat = 40
    public static let userImageSize: CGFloat = 60
    public static let wishRowThumbnailSize: CGFloat = 64
    public static let fabSize: CGFloat = 64
    public static let newItemImageSize: CGFloat = 140
    
    public static let emptyListImageSize: CGFloat = 100
    public static let minimumGestureSize: CGFloat = 100
    
    /// Legacy compact card sizes (e.g. To Give).
    public static let wishListCardWidth: CGFloat = 100
    public static let wishListCardWidthMax: CGFloat = 120
    public static let wishListCardHeight: CGFloat = 160

    /// WishLists home grid: square cover + text below, flexible column width.
    public static let wishListHomeGridCoverAspectRatio: CGFloat = 1.0
    public static let wishListHomeGridSpacing: CGFloat = 12
    /// Home grid columns; one column at accessibility text sizes, where two cards are too narrow.
    public static let wishListHomeGridColumns = 2
    public static let wishListHomeGridColumnsAccessibility = 1
    /// Outline gift / SF Symbol size centered in home-grid tile covers.
    public static let wishListHomeGridTileIconSize: CGFloat = 22
    public static let homeGridTabUnderlineHeight: CGFloat = 3
    public static let homeGridTabDividerHeight: CGFloat = 1
    
    public static let toGiveCardViewHeight: CGFloat = 140
    public static let toGiveCardViewWidth: CGFloat = 100
    
    public static let borderThin: CGFloat = 1
    public static let grabberHeight: CGFloat = 2
    public static let grabberWidth: CGFloat = 20
    
    public static let indicatorOffset: CGFloat = 10
    
}
