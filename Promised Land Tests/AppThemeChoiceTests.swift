import Foundation
import SwiftUI
import Testing
import UIKit
@testable import Promised_Land

@Suite("Stage 37 shared themes")
struct AppThemeChoiceTests {
    @Test("Match iPhone follows the system; fixed themes ignore it")
    func resolver() {
        #expect(AppThemeChoice.system.resolved(for: .light) == .cream)
        #expect(AppThemeChoice.system.resolved(for: .dark) == .night)
        for (choice, expected) in [(AppThemeChoice.cream, ReaderTheme.cream), (.clay, .clay), (.night, .night)] {
            #expect(choice.resolved(for: .light) == expected)
            #expect(choice.resolved(for: .dark) == expected)
        }
    }

    @Test("Unset choice preserves existing users and follows system for new users")
    func defaults() throws {
        let suite = "Stage37.defaults.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        AppThemeChoice.initializeDefault(in: defaults)
        #expect(defaults.string(forKey: ReaderSettings.theme) == "system")
        defaults.removeObject(forKey: ReaderSettings.theme)
        defaults.set(true, forKey: StorageKeys.hasOnboarded)
        AppThemeChoice.initializeDefault(in: defaults)
        #expect(defaults.string(forKey: ReaderSettings.theme) == "cream")
        for choice in AppThemeChoice.allCases {
            defaults.set(choice.rawValue, forKey: ReaderSettings.theme)
            AppThemeChoice.initializeDefault(in: defaults)
            #expect(defaults.string(forKey: ReaderSettings.theme) == choice.rawValue)
        }
    }

    @Test("Old saved avatars retain their original parts and colours")
    func oldAvatar() throws {
        let data = Data(#"{"version":1,"sex":"female","skin":"warm","hair":"longStraight","hairColour":"brown","head":"veil","robeColour":"terracotta"}"#.utf8)
        let avatar = try JSONDecoder().decode(AvatarConfig.self, from: data)
        #expect(avatar.skin == .warm)
        #expect(avatar.hairColour == .brown)
        #expect(avatar.hair == .longStraight)
        #expect(avatar.head == .veil)
        #expect(avatar.robeColour == .terracotta)
        #expect(try JSONDecoder().decode(AvatarConfig.self, from: JSONEncoder().encode(avatar)) == avatar)
    }

    @Test("Legacy player migration keeps its original palette")
    func legacyAvatar() {
        let avatar = AvatarConfig.migrated(robe: "#E39A7E", skin: "#DBA67E", hair: "long",
                                           hairColor: "#2E2420", sash: "#7A4A2A", sandals: "tan",
                                           beard: "none", covering: "none", coveringColor: "")
        #expect(avatar.skin == .tan)
        #expect(avatar.hairColour == .darkBrown)
    }

    @Test("Journey presets match D11")
    func presets() {
        for id in ["abraham", "moses", "samson", "david", "jonah", "jesus", "paul",
                   "sarah", "ruth", "mary", "solomon", "daniel", "john"] {
            let avatar = AvatarPresets.config(for: id)
            #expect(avatar.skin == (["sarah", "ruth", "mary", "solomon", "daniel", "john"].contains(id) ? .lighterTan : .tan))
            let hair: HairColour = ["abraham", "moses"].contains(id) ? .white : id == "david" ? .auburn : .black
            #expect(avatar.hairColour == hair)
        }
        #expect(SkinTone.lighterTan.hex == "#DBA67E")
        #expect(HairColour.black.hex == "#2E2420")
    }
}
