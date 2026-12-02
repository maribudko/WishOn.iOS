import SwiftUI
import Testing
import UIKit
@testable import WODesign

@MainActor
struct WishListCardViewTests {
    private let columnWidth: CGFloat = 170

    @Test func coverAspectRatioDoesNotChangeCardSize() {
        let tall = cardSize(cover: CGSize(width: 300, height: 1200))
        let wide = cardSize(cover: CGSize(width: 1200, height: 300))
        let square = cardSize(cover: CGSize(width: 600, height: 600))

        #expect(tall == square)
        #expect(wide == square)
        #expect(square.width == columnWidth)
    }

    @Test func titleLengthDoesNotChangeCardHeight() {
        let short = cardSize(name: "Party")
        let long = cardSize(name: "A very long wishlist name that needs two lines in a grid cell")

        #expect(short == long)
    }

    private func cardSize(cover: CGSize = CGSize(width: 600, height: 600), name: String = "Birthday") -> CGSize {
        let viewState = WishListCardViewState(
            imageName: "",
            name: name,
            subtitle: "19.05.2027",
            avatar: avatar(size: cover)
        )
        let host = UIHostingController(rootView: WishListCardView(viewState: viewState))
        return host.sizeThatFits(in: CGSize(width: columnWidth, height: .greatestFiniteMagnitude))
    }

    /// A solid image of the given size, encoded the way covers are stored.
    private func avatar(size: CGSize) -> String {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
        return image.jpegData(compressionQuality: 0.5)!.base64EncodedString()
    }
}
