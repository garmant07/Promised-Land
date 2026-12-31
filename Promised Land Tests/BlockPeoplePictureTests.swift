import SwiftUI
import Testing
@testable import Promised_Land

extension ImageRenderingTests {
    @Suite(.serialized)
    @MainActor
    struct BlockPeoplePictureTests {
        @Test func selectsTheSmallestAdequateSize() {
            #expect(BlockPeoplePictures.Size(blockSize: 0.33, displayScale: 3) == .one)
            #expect(BlockPeoplePictures.Size(blockSize: 0.34, displayScale: 3) == .two)
            #expect(BlockPeoplePictures.Size(blockSize: 0.68, displayScale: 3) == .four)
            #expect(BlockPeoplePictures.Size(blockSize: 2, displayScale: 3) == .four)
        }

        @Test func loadsAllPosesWithoutRenderingInTheCanvas() async throws {
            let pictures = BlockPeoplePictures()
            let look = AvatarConfig()
            let request = BlockPeoplePictures.Request(player: look, characters: [], size: .two)
            let person = BlockPeoplePictures.Person.player(look)
            let pose = BlockPeoplePictures.Pose(facing: .upLeft, step: -1)
            #expect(pictures.frame(for: person, pose: pose, size: .two) == nil)
            await pictures.prepare(request, playerFacing: .upLeft, characterFacings: [:])
            let initialDraws = await pictures.worker.draws
            #expect(initialDraws == 12)
            let generation = pictures.generation
            let frame = try #require(pictures.frame(for: person, pose: pose, size: .two))
            let point = CGPoint(x: 40, y: 80)
            for _ in 0..<100 {
                let output = ImageRenderer(content: Canvas { context, _ in
                    pictures.frame(for: person, pose: pose, size: .two)?.draw(in: context, at: point, blockSize: 1)
                }.frame(width: 80, height: 96))
                #expect(output.cgImage != nil)
            }
            #expect(await pictures.worker.draws == initialDraws)
            #expect(pictures.generation == generation)
            #expect(pictures.frame(for: person, pose: pose, size: .four)?.image === frame.image)
        }

        @Test func changesLookAndRepopulatesAfterPurge() async throws {
            let pictures = BlockPeoplePictures()
            let old = AvatarConfig()
            var new = old
            new.robeColour = .skyBlue
            let pose = BlockPeoplePictures.Pose(facing: .downLeft)
            await pictures.prepare(.init(player: old, characters: [], size: .two),
                                   playerFacing: .downLeft, characterFacings: [:])
            let first = try #require(pictures.frame(for: .player(old), pose: pose, size: .two))
            #expect(pictures.frame(for: .player(new), pose: pose, size: .two) == nil)
            await pictures.prepare(.init(player: new, characters: [], size: .four),
                                   playerFacing: .downLeft, characterFacings: [:])
            let second = try #require(pictures.frame(for: .player(new), pose: pose, size: .four))
            #expect(first.image !== second.image)
            #expect(pictures.frame(for: .player(old), pose: pose, size: .two) == nil)
            pictures.purge(keepingPreferredSize: true)
            #expect(pictures.frame(for: .player(new), pose: pose, size: .four)?.image === second.image)
            pictures.purge(keepingPreferredSize: false)
            #expect(pictures.frame(for: .player(new), pose: pose, size: .four) == nil)
            await pictures.prepare(.init(player: new, characters: [], size: .four),
                                   playerFacing: .downLeft, characterFacings: [:])
            #expect(pictures.frame(for: .player(new), pose: pose, size: .four) != nil)
        }

        @Test func samsonOnlyBringsHisPillarWhileStanding() async throws {
            let worker = BlockPeoplePictures.Worker()
            let person = BlockPeoplePictures.Person.character("samson")
            for direction in [VillagerFacing.downLeft, .downRight, .upRight, .upLeft] {
                let still = try #require(await worker.make(person, pose: .init(facing: direction), size: .four))
                let walking = try #require(await worker.make(person, pose: .init(facing: direction, walking: true), size: .four))
                #expect(still.rect != walking.rect)
                #expect(still.rect.maxY > walking.rect.maxY || still.rect.width > walking.rect.width ||
                        still.rect.minY < walking.rect.minY)
            }
        }

        @Test func openIslandsKeepTheirOwnPicturesAndPurgeTogether() async throws {
            let home = BlockPeoplePictures()
            let other = BlockPeoplePictures()
            let homeLook = AvatarConfig()
            var otherLook = homeLook
            otherLook.robeColour = .sage
            let pose = BlockPeoplePictures.Pose(facing: .downLeft)
            await home.prepare(.init(player: homeLook, characters: [], size: .one),
                               playerFacing: .downLeft, characterFacings: [:])
            let first = try #require(home.frame(for: .player(homeLook), pose: pose, size: .one))
            await other.prepare(.init(player: otherLook, characters: [], size: .two),
                                playerFacing: .downLeft, characterFacings: [:])
            #expect(home.frame(for: .player(homeLook), pose: pose, size: .one)?.image === first.image)
            #expect(other.frame(for: .player(otherLook), pose: pose, size: .two) != nil)
            BlockPeoplePictures.purgeAll(keepingPreferredSize: false)
            #expect(home.frame(for: .player(homeLook), pose: pose, size: .one) == nil)
            #expect(other.frame(for: .player(otherLook), pose: pose, size: .two) == nil)
        }
    }
}
