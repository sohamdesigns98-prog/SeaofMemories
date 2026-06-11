//
//  SeaMemoriesApp.swift
//  SeaMemories
//
//  Created by Soham Mundhe on 26/5/2026.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
import CoreText
#endif
import SwiftData

@main
struct SeaMemoriesApp: App {
    init() {
        #if canImport(UIKit)
        FontLoader.registerCustomFonts()
        #endif
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Bottle.self, TidepoolCollection.self])

    }
}

#if canImport(UIKit)
/// Belt-and-braces font loader: registers the bundled `.ttf` files at launch
/// via CoreText. This makes the app resilient to `UIAppFonts` / synchronized
/// group quirks — as long as the files reach the bundle, they get registered.
enum FontLoader {
    /// Filenames (without extension) we expect to find inside the bundle.
    static let fontFilenames: [String] = [
        "GeistMono-Regular",
        "GeistMono-Medium",
        "GeistMono-SemiBold",
        "GeistMono-Bold",
        "publico-text-roman"
    ]

    static func registerCustomFonts() {
        let bundle = Bundle.main

        for name in fontFilenames {
            let url = bundle.url(forResource: name, withExtension: "ttf")
                ?? bundle.url(forResource: name, withExtension: "otf")

            guard let url else {
                #if DEBUG
                print("[Fonts] ❌ Missing in bundle: \(name).ttf — file not copied as a resource. Check Build Phases → Copy Bundle Resources.")
                #endif
                continue
            }

            var error: Unmanaged<CFError>?
            let success = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)

            #if DEBUG
            if success {
                print("[Fonts] ✅ Registered \(name)")
            } else if let err = error?.takeRetainedValue() {
                let domain = CFErrorGetDomain(err) as String? ?? "?"
                let code = CFErrorGetCode(err)
                if domain == kCTFontManagerErrorDomain as String && code == CTFontManagerError.alreadyRegistered.rawValue {
                    print("[Fonts] ✅ Already registered (via UIAppFonts): \(name)")
                } else {
                    print("[Fonts] ⚠️ Could not register \(name): \(err)")
                }
            }
            #endif
        }

        #if DEBUG
        let geist = UIFont.familyNames.filter { $0.lowercased().contains("geist") }
        if geist.isEmpty {
            print("[Fonts] ❌ No Geist family registered after loader ran.")
        } else {
            for family in geist.sorted() {
                print("[Fonts] Family: \(family) → \(UIFont.fontNames(forFamilyName: family))")
            }
        }
        #endif
    }
}
#endif
