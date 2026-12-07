import Foundation
import Testing
import WOCore
import WOResources
@testable import WONewWishListFeature

struct WishDisplayTests {
    private let locale = Locale(identifier: "en_US")

    private func wish(price: Double?, currency: String) -> Wish {
        Wish(id: UUID(), name: "Gift", image: "", price: price, currency: currency, link: "", isTaken: false)
    }

    @Test func wholeAmountHasNoDecimals() {
        #expect(WishDisplay.price(for: wish(price: 6, currency: L10n.eur), locale: locale) == "€6")
    }

    @Test func fractionalAmountAlwaysHasTwoDecimals() {
        #expect(WishDisplay.price(for: wish(price: 89.9, currency: L10n.eur), locale: locale) == "€89.90")
        #expect(WishDisplay.price(for: wish(price: 3.5, currency: L10n.usd), locale: locale) == "$3.50")
        #expect(WishDisplay.price(for: wish(price: 19.99, currency: L10n.usd), locale: locale) == "$19.99")
    }

    @Test func otherCurrencyGoesAfterTheAmount() {
        #expect(WishDisplay.price(for: wish(price: 1200.5, currency: "PLN"), locale: locale) == "1,200.50 PLN")
        #expect(WishDisplay.price(for: wish(price: 10, currency: ""), locale: locale) == "10")
    }

    @Test func noPriceShowsNothing() {
        #expect(WishDisplay.price(for: wish(price: nil, currency: L10n.eur), locale: locale) == nil)
    }
}
