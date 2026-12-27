import SwiftUI

extension BatchSeventeenArt {
    func drawDaniel(_ sprite: CodeSprite) {
        switch sprite {
            case .exileCourt1: exileCourt(1)
            case .exileCourt2: exileCourt(2)
            case .exileCourt3: exileCourt(3)
            case .exileCourt4: exileCourt(4)
            case .exileCourt5: exileCourt(5)
            case .exileCourt6: exileCourt(6)
            case .exileCourt7: exileCourt(7)
            case .exileCourt8: exileCourt(8)
            case .exileCourt9: exileCourt(9)
            case .exileCourt10: exileCourt(10)
            case .tigrisRiver1: tigrisRiver(0)
            case .tigrisRiver2: tigrisRiver(1)
            case .gardenPlate: gardenPlate()
            case .dreamStatue1: dreamStatue(1)
            case .dreamStatue2: dreamStatue(2)
            case .fieryFurnace1: fieryFurnace(1)
            case .fieryFurnace2: fieryFurnace(2)
            case .greatTree1: greatTree(1)
            case .greatTree2: greatTree(2)
            case .greatTree3: greatTree(3)
            case .wallWriting: wallWriting()
            case .lionsDen1: lionsDen(1)
            case .lionsDen2: lionsDen(2)
            case .cloudThrone: cloudThrone()
            case .ramGoat: ramGoat()
            case .threePrayers: threePrayers()
            case .twoKings: twoKings()
            case .shiningStars: shiningStars()
            default: break
        }
    }
}
