//
//  File.swift
//  WOCore
//
//  Created by Mari Budko on 31.07.2025.
//

import Foundation
import FirebaseAuth
import FirebaseCore

public final class CurrentUserManager: ObservableObject {
    public static let shared = CurrentUserManager()

    public static func signedInUid() -> String? {
        guard FirebaseApp.app() != nil else { return nil }
        return shared.currentUser?.uid
    }
    
    @Published public private(set) var currentUser: User?
    @Published public private(set) var isLoggedIn: Bool = false
    @Published public private(set) var userName: String?
    @Published public private(set) var userEmail: String?
    
    private var handle: AuthStateDidChangeListenerHandle?
    
    private init() {
        // Start from the cached user, so a signed-in user doesn't see Login
        // for a moment while the listener's first callback is on its way.
        apply(Auth.auth().currentUser)
        handle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            self?.apply(user)
        }
    }

    private func apply(_ user: User?) {
        currentUser = user
        isLoggedIn = user != nil
        userName = user?.displayName
        userEmail = user?.email
    }

    deinit {
        if let handle = handle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }
    
    public func logout(completion: ((Error?) -> Void)? = nil) {
        do {
            try Auth.auth().signOut()
            completion?(nil)
        } catch let signOutError {
            completion?(signOutError)
        }
    }
}
