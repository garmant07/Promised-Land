import CoreGraphics
import Testing
@testable import Promised_Land

@MainActor
struct IslandBlockPeoplePoseTests {
    @Test func directionsAndStopping() {
        let directions: [(CGFloat, CGFloat, VillagerFacing, VillagerFacing)] = [
            (0, 1, .downLeft, .downLeft), (1, 0, .downRight, .downRight),
            (0, -1, .upRight, .downRight), (-1, 0, .upLeft, .downLeft)
        ]
        for (dx, dy, walking, standing) in directions {
            let facing = VillagerFacing(dx: dx, dy: dy)
            let moving = BlockPeoplePictures.Pose.island(facing: facing, time: 0.25, moving: true, reduceMotion: false)
            let stopped = BlockPeoplePictures.Pose.island(facing: facing, time: 0.25, moving: false, reduceMotion: false)
            let still = BlockPeoplePictures.Pose.island(facing: facing, time: 0.25, moving: true, reduceMotion: true)
            #expect(moving == .init(facing: walking, step: 1, walking: true))
            #expect(stopped == .init(facing: standing))
            #expect(still == stopped)
        }
        let steps = [0.05, 0.25, 0.45, 0.65, 0.85].map {
            BlockPeoplePictures.Pose.island(facing: .downLeft, time: $0, moving: true, reduceMotion: false).step
        }
        #expect(steps == [0, 1, 0, -1, 0])
    }

    @Test func charactersUseTheirOwnClockAndTurnToTalk() {
        let character = IslandCharacter(id: "samson", characterId: "samson", name: "Samson", line: "",
                                        look: .default, home: .zero, radius: 2)
        for time in [0.25, 10.45, 20.65, 30.85] {
            let point = character.position(at: time)
            let next = character.position(at: time + 0.1)
            let facing = VillagerFacing(dx: next.x - point.x, dy: next.y - point.y)
            let moving = character.pose(at: time, talking: false, reduceMotion: false)
            #expect(moving.facing == facing && moving.walking)
            let still = BlockPeoplePictures.Pose(facing: facing.towardViewer)
            #expect(character.pose(at: time, talking: true, reduceMotion: false) == still)
            #expect(character.pose(at: time, talking: false, reduceMotion: true) == still)
        }
    }

    @Test func tapAreaUsesGroundPoint() {
        let rect = PlatformScene.personTapRect(at: CGPoint(x: 100, y: 200), blockSize: 0.5)
        #expect(rect == CGRect(x: 87, y: 162, width: 26, height: 43))
    }

    @Test func playerNameFollowsPannedGroundPoint() {
        let feet = CGPoint(x: 132, y: 256)
        let slide = CGSize(width: -3, height: 6)
        let position = PlatformScene.playerNamePoint(feet: feet, slide: slide, blockSize: 0.5)
        #expect(CGPoint(x: position.x + slide.width, y: position.y + slide.height) == CGPoint(x: 132, y: 204))
    }
}
