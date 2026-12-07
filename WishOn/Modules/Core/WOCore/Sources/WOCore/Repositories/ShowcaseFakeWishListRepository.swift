//
//  ShowcaseFakeWishListRepository.swift
//  WOCore
//

import Combine
import Foundation
import UIKit

/// Fake data that looks like a real account: photo covers of different shapes, long and
/// non-Latin names, a checklist with done items. Used for screenshots, where layout bugs
/// only show up with data like this (a tall photo stretching its card, a two-line title).
/// Unit tests keep using `FakeWishListRepository`, whose data they count on.
public final class ShowcaseFakeWishListRepository: WishListRepositoryProtocol {

    public init() {}

    public static func wishLists(now: Date = Date()) -> [WishList] {
        let calendar = Calendar.current
        let inDays = { (days: Int) in calendar.date(byAdding: .day, value: days, to: now) }
        return [
            WishList(
                id: UUID(),
                name: "Для Фели",
                image: nil,
                avatar: cover(width: 600, height: 1200, colors: [.systemOrange, .systemBrown]),
                eventDate: nil,
                wishes: [
                    wish("Когтеточка-домик с гамаком и тремя уровнями", price: 89.9, currency: "EUR"),
                    wish("Лакомства", price: 6, currency: "EUR"),
                    wish("Мышка", price: nil, currency: "")
                ],
                description: "Подарки для кошки", // tall photo cover
                createdAt: now
            ),
            WishList(
                id: UUID(),
                name: "ДР",
                image: nil,
                avatar: cover(width: 1600, height: 600, colors: [.systemIndigo, .systemTeal]),
                eventDate: inDays(160),
                wishes: [wish("Headphones", price: 199, currency: "USD")],
                description: "День рождения", // wide photo cover
                createdAt: now
            ),
            WishList(
                id: UUID(),
                name: "A very long wishlist name that needs two lines in a grid cell",
                image: nil,
                avatar: cover(width: 900, height: 900, colors: [.systemPink, .systemPurple]),
                eventDate: inDays(30),
                wishes: [],
                description: "Ideas for the whole family", // square cover, two-line title
                createdAt: now
            ),
            WishList(
                id: UUID(),
                name: "Wish List",
                image: "gift",
                eventDate: inDays(24),
                wishes: [],
                description: "Year-end wishes", // SF Symbol cover
                createdAt: now
            ),
            WishList(
                id: UUID(),
                name: "Покупки на дачу",
                image: nil,
                eventDate: nil,
                wishes: [
                    wish("Шланг 20 м", price: 25, currency: "EUR", isCompleted: true),
                    wish("Семена томатов", price: 3.5, currency: "EUR"),
                    wish("Перчатки", price: nil, currency: "", isCompleted: true)
                ],
                description: "Чек-лист", // checklist, no cover
                createdAt: now,
                kind: .list
            )
        ]
    }

    public func fetchWishLists() -> AnyPublisher<[WishList], any Error> {
        Just(Self.wishLists())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    public func addWishList(_ wishList: WishList) -> AnyPublisher<Void, any Error> {
        Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    public func deleteWishList(_ id: String) -> AnyPublisher<Void, any Error> {
        Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }

    private static func wish(_ name: String, price: Double?, currency: String, isCompleted: Bool = false) -> Wish {
        Wish(
            id: UUID(),
            name: name,
            image: "",
            price: price,
            currency: currency,
            link: "",
            isTaken: false,
            isCompleted: isCompleted
        )
    }

    /// A gradient photo stand-in with a frame and a centre cross, so cropping and stretching
    /// are visible on a screenshot. Encoded the way covers are stored (`WishList.avatar`).
    private static func cover(width: CGFloat, height: CGFloat, colors: [UIColor]) -> String? {
        let size = CGSize(width: width, height: height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cgContext = context.cgContext
            let cgColors = colors.map(\.cgColor) as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cgColors, locations: nil) {
                cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: width, y: height), options: [])
            }
            UIColor.white.withAlphaComponent(0.8).setStroke()
            let frame = UIBezierPath(rect: CGRect(origin: .zero, size: size).insetBy(dx: 12, dy: 12))
            frame.lineWidth = 24
            frame.stroke()
            let cross = UIBezierPath()
            cross.move(to: CGPoint(x: width / 2, y: height / 2 - 80))
            cross.addLine(to: CGPoint(x: width / 2, y: height / 2 + 80))
            cross.move(to: CGPoint(x: width / 2 - 80, y: height / 2))
            cross.addLine(to: CGPoint(x: width / 2 + 80, y: height / 2))
            cross.lineWidth = 16
            cross.stroke()
        }
        return image.jpegData(compressionQuality: 0.7)?.base64EncodedString()
    }
}
