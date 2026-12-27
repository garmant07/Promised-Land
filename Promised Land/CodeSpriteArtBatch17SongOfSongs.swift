import SwiftUI

extension BatchSeventeenArt {
    func loveSeal() {
        rd(0, 0, 0, 38, 4, rock)
        rd(0, 0, 4, 26, 5, wall)
        box(0, 0, 9, 11, 8, 20, rock)
        box(0, 0, 29, 14, 10, 4, gold)
        let H: [G] = [2, 5, 9, 12, 15, 17, 18]
        for (index, w) in (H as [G]).enumerated() {
            let i = G(index)
            box(0, 0, (33 + (i * 5)), w, 4.4, 5.2, red)
        }
        for s in [-(1), 1] as [G] {
            box((s * 9.4), 0, 68, 8, 4.4, 5, red)
            box((s * 9.4), 0, 73, 5, 4.4, 3.4, red)
        }
        box(-(8), 4.8, 56, 3, 0.4, 12, peach)
        box(7, 4.8, 48, 1.6, 0.4, 8, gold)
        for (x, y) in [(-(24), 20), (22, 24), (28, -(14))] as [(G, G)] {
            flame(x, y, ((x < 0) ? 4 : 4), 0.7)
        }
    }

    func drawSongOfSongs(_ sprite: CodeSprite) {
        switch sprite {
            case .lockedGarden1: lockedGarden(1)
            case .lockedGarden2: lockedGarden(2)
            case .lockedGarden3: lockedGarden(3)
            case .lockedGarden4: lockedGarden(4)
            case .lockedGarden5: lockedGarden(5)
            case .lockedGarden6: lockedGarden(6)
            case .lockedGarden7: lockedGarden(7)
            case .lockedGarden8: lockedGarden(8)
            case .songVineyard1: songVineyard(1)
            case .songVineyard2: songVineyard(2)
            case .songVineyard3: songVineyard(3)
            case .lilyMeadow1: lilyMeadow(0)
            case .lilyMeadow2: lilyMeadow(1)
            case .lilyMeadow3: lilyMeadow(2)
            case .spiceHill1: spiceHill(1)
            case .spiceHill2: spiceHill(2)
            case .spiceTable: spiceTable()
            case .littleFoxes: littleFoxes()
            case .doveRock: doveRock()
            case .weddingCarriage: weddingCarriage()
            case .shieldTower: shieldTower()
            case .nutOrchard: nutOrchard()
            case .loveSeal: loveSeal()
            default: break
        }
    }
}
