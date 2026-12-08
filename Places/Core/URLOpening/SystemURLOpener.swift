//
//  SystemURLOpener.swift
//  Places
//
//  Created by Stijn Smit on 08/12/2026.
//

import UIKit

struct SystemURLOpener: URLOpener {
    func open(_ url: URL) async -> Bool {
        await UIApplication.shared.open(url)
    }
}
