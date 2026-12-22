import SwiftUI

extension BatchSixArt {
    func drawLukeJohnActs(_ sprite: CodeSprite) {
        switch sprite {
        case .road:
            let s: Faces = (E.stoneShade, E.stoneShade, E.wallTop)
            for i in stride(from: 0, to: 9, by: CGFloat(1)) {
                let o: CGFloat = [0, 1.5, 3, 2, 0, -2, -3, -1.5, 0][Int(i)]
                box(((i * 18) - 72), o, 0, 9.2, 13, 2, s)
            }
            for i in stride(from: 0, to: 9, by: CGFloat(1)) {
                let o: CGFloat = [0, 1.5, 3, 2, 0, -2, -3, -1.5, 0][Int(i)]
                for j in [-6, 6] as [CGFloat] {
                    box((((i * 18) - 72) + ((j > 0) ? 3 : -1)), (o + j), 2, ((j > 0) ? 5 : 7), 4.6, 0.7, ((i + j).truncatingRemainder(dividingBy: 4) != 0 ? rock : flat(E.stone)))
                }
            }
        case .stable:
            box(0, 0, 0, 62, 48, 6, rock)
            box(2, 2, 6, 54, 40, 1.5, gold)
            box(0, -40, 6, 60, 7, 72, wall)
            for (x, z) in [(-30, 20), (8, 44), (34, 18)] as [(CGFloat, CGFloat)] {
                box(x, -32.6, z, 9, 0.5, 9, rock)
            }
            box(-54, 2, 6, 7, 40, 72, wall)
            box(30, -22, 7.5, 17, 9, 16, gold)
            box(30, -22, 23, 12, 7, 8, gold)
            for x in [-22, 14] as [CGFloat] {
                for y in [-6, 14] as [CGFloat] {
                    box(x, y, 7, 3, 3, 16, wood)
                }
            }
            box(-4, 4, 20, 25, 14, 6, wood)
            box(-4, 4, 26, 28, 17, 7, woodL)
            box(-4, 4, 33, 23, 12, 5, gold)
            box(-6, 4, 38, 13, 8, 8, linen)
            box(9, 4, 38, 5, 6, 8, red)
            box(54, 40, 6, 4, 4, 72, wood)
            box(-54, 42, 6, 4, 3, 72, wood)
            box(0, -2, 78, 68, 52, 5, wood)
            thatch(0, -2, 83, 66, 50, 26)
            box(34, 30, 64, 1.2, 1.2, 14, wood)
            box(34, 30, 52, 5, 5, 12, lit)
        case .hillHomes:
            box(0, 0, 0, 62, 58, 14, leaf)
            box(-12, -12, 14, 46, 42, 14, leaf)
            box(-24, -24, 28, 30, 28, 14, leaf)
            for (x, y, z, a, h) in [(-26, -26, 42, 18, 44), (28, -24, 28, 14, 36), (-26, 24, 28, 14, 34)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
                box(x, y, z, a, a, h, wall)
                win((x - 4), ((y + a) + 0.6), z, 4, 18)
                winR(((x + a) + 0.6), y, (z + (h * 0.5)), 4, 9)
                box(x, y, (z + h), (a + 2.5), (a + 2.5), 5, clay)
                box(x, y, ((z + h) + 4), (a - 1), (a - 1), 2, rock)
            }
            for i in stride(from: 0, to: 5, by: CGFloat(1)) {
                box((4 + (i * 2)), (8 + (i * 10)), 0, 8, 5, (38 - (i * 7)), rock)
            }
            box(40, 38, 14, 14, 14, 32, wall)
            win(36, 52.6, 14, 4, 17)
            winR(54.6, 38, 30, 4, 9)
            box(40, 38, 46, 16.5, 16.5, 5, clay)
            box(40, 38, 50, 13, 13, 2, rock)
            box(-40, 46, 14, 8, 8, 16, leaf)
        case .inn1:
            innHouse(1)
        case .inn2:
            innHouse(2)
        case .donkey:
            let c: Faces = (E.stoneShade, E.woodLight, E.stone)
            for i in [-34, 32] as [CGFloat] {
                for j in [-13, 13] as [CGFloat] {
                    box(i, j, 0, 6.5, 6.5, 8, dark)
                    box(i, j, 8, 5.5, 5.5, 38, c)
                }
            }
            box(-52, 0, 32, 3.5, 4, 40, c)
            box(-52, 0, 26, 5, 6, 12, dark)
            box(0, 0, 44, 46, 21, 38, c)
            box(-2, 0, 60, 20, 22.5, 23, clay)
            box(-2, 0, 83, 17, 18, 4, gold)
            for j in [-24, 24] as [CGFloat] {
                box(-2, j, 46, 14, 7, 26, woodL)
            }
            box(38, 0, 74, 12, 11, 40, c)
            box(28, 0, 82, 3.5, 5, 36, dark)
            box(56, 0, 102, 22, 12, 23, c)
            box(76, 0, 101, 6, 11, 15, linen)
            for j in [-8, 8] as [CGFloat] {
                box(40, j, 122, 4, 4, 30, c)
            }
            box(56, 12.5, 112, 2.6, 0.5, 5, hole)
        case .table:
            for (x, c) in [(-38, clay), (0, grape), (38, clay)] as [(CGFloat, Faces)] {
                box(x, -40, 0, 14, 10, 10, c)
            }
            for x in [-52, 52] as [CGFloat] {
                for y in [-14, 14] as [CGFloat] {
                    box(x, y, 0, 4, 4, 28, wood)
                }
            }
            box(0, 0, 28, 62, 22, 6, wood)
            box(0, 0, 34, 64, 24, 2, linen)
            box(0, 24.4, 22, 64, 0.6, 13, linen)
            box(0, 0, 36, 64, 8, 0.6, gold)
            for x in [-46, -16] as [CGFloat] {
                box(x, -4, 36.6, 10, 8, 9, (E.goldShade, E.woodLight, E.goldDome))
            }
            box(12, -8, 36.6, 7, 7, 20, clay)
            box(12, -8, 56, 4.5, 4.5, 6, clay)
            box(36, 0, 36.6, 13, 11, 5, wood)
            for (i, j) in [(-5, -4), (5, -4), (0, 4)] as [(CGFloat, CGFloat)] {
                box((36 + i), j, 41, 4.5, 4.5, 7, grape)
            }
            for x in [-32, 0, 22, 54] as [CGFloat] {
                box(x, 14, 36.6, 3.4, 3.4, 8, gold)
            }
            for (x, c) in [(-38, grape), (0, clay), (38, grape)] as [(CGFloat, Faces)] {
                box(x, 42, 0, 14, 10, 10, c)
            }
        case .stoneJars:
            for y in [-24, 24] as [CGFloat] {
                for x in [-44, 0, 44] as [CGFloat] {
                    box(x, y, 0, 12, 12, 6, rock)
                    box(x, y, 6, 19, 18, 44, rock)
                    box(x, y, 50, 12, 12, 8, wall)
                    box(x, y, 58, 16, 15, 6, rock)
                    box(x, y, 64, 11, 10, 0.6, ((x + y).truncatingRemainder(dividingBy: 5) != 0 ? flat(E.waterShine) : flat(E.dome)))
                }
            }
        case .jacobsWell:
            box(0, 0, 0, 62, 58, 8, rock)
            box(0, 0, 8, 50, 46, 8, wall)
            for (x, y, a, b) in [(0, -26, 34, 8), (-26, 0, 8, 34)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                for r in stride(from: 0, to: 2, by: CGFloat(1)) {
                    box(x, y, (16 + (r * 15)), a, b, 14.4, (r != 0 ? wall : rock))
                }
            }
            box(0, 0, 16, 19, 19, 20, flat(E.water))
            for (x, y, a, b) in [(26, 0, 8, 34), (0, 26, 34, 8)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
                for r in stride(from: 0, to: 2, by: CGFloat(1)) {
                    box(x, y, (16 + (r * 15)), a, b, 14.4, (r != 0 ? wall : rock))
                }
            }
            for x in [-40, 40] as [CGFloat] {
                box(x, 0, 8, 4, 4, 112, wood)
            }
            box(0, 0, 114, 50, 5, 8, wood)
            box(0, 0, 108, 9, 9, 18, woodL)
            box(0, 0, 60, 1.3, 1.3, 50, linen)
            box(0, 0, 44, 8, 8, 16, clay)
            box(0, 0, 60, 9.5, 9.5, 3, clay)
            box(50, 48, 8, 10, 9, 22, clay)
            box(50, 48, 30, 6, 5, 7, clay)
            box(50, 48, 37, 8, 7, 3, clay)
        case .canaHouse1:
            cana(1)
        case .canaHouse2:
            cana(2)
        case .canaHouse3:
            cana(3)
        case .vineyard1:
            vines(1)
        case .vineyard2:
            vines(2)
        case .gardenTomb1:
            tomb(1)
        case .gardenTomb2:
            tomb(2)
        case .upperRoom1:
            upper(1)
        case .upperRoom2:
            upper(2)
        case .upperRoom3:
            upper(3)
        case .upperRoom4:
            upper(4)
        case .paulShip:
            cargo()
        case .shipwreck:
            wreck()
        case .scrollDesk:
            box(0, 0, 0, 58, 34, 8, wood)
            for x in [-46, 46] as [CGFloat] {
                box(x, 0, 8, 6, 24, 48, wood)
            }
            box(0, 0, 30, 46, 20, 5, wood)
            for (x, c) in [(-28, linen), (-10, gold), (10, linen), (28, clay)] as [(CGFloat, Faces)] {
                box(x, 4, 35, 6, 16, 10, c)
            }
            box(0, 0, 56, 58, 32, 7, woodL)
            box(0, 0, 63, 38, 20, 1.4, linen)
            for i in stride(from: 0, to: 5, by: CGFloat(1)) {
                for x in [-18, 18] as [CGFloat] {
                    box(x, (-13 + (i * 6.4)), 64.4, (13 - (i.truncatingRemainder(dividingBy: 2) * 3)), 1.1, 0.5, flat(E.woodDark))
                }
            }
            for x in [-42, 42] as [CGFloat] {
                box(x, 0, 63, 5, 22, 11, linen)
                box(x, 0, 66, 3, 28, 5, wood)
            }
        default: break
        }
    }

    private func lowWall(_ x: CGFloat, _ y: CGFloat, _ len: CGFloat, _ along: String, _ h: CGFloat = 20) {
        let n: CGFloat = round((len / 11))
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            let o: CGFloat = ((((i - ((n - 1) / 2)) * 2) * len) / n)
            ((along == "u") ? box((x + o), y, 0, ((len / n) - 0.4), 5, h, (i.truncatingRemainder(dividingBy: 3) != 0 ? wall : rock)) : box(x, (y + o), 0, 5, ((len / n) - 0.4), h, (i.truncatingRemainder(dividingBy: 3) != 0 ? wall : rock)))
        }
    }

    private func innHouse(_ n: CGFloat) {
        let w: Faces = ((n > 1) ? lit : hole)
        box(0, -2, 0, 66, 56, 5, rock)
        box(4, -32, 5, 54, 22, 60, wall)
        for x in [-18, 8, 40] as [CGFloat] {
            win(x, -9.4, 32, 5, 14, w)
        }
        win(22, -9.4, 5, 8, 30)
        winR(58.6, -32, 32, 6, 14, w)
        box(4, -32, 65, 57, 25, 7, clay)
        box(4, -32, 70, 52, 20, 2, rock)
        if (n > 1) {
            box(-10, -34, 72, 38, 17, 46, wall)
            for x in [-34, -10, 14] as [CGFloat] {
                win(x, -16.4, 88, 5, 15, lit)
            }
            winR(28.6, -34, 88, 5, 15, lit)
            box(-10, -34, 118, 42, 21, 7, clay)
            box(-10, -34, 124, 37, 16, 2, rock)
            for x in [-46, -10, 26] as [CGFloat] {
                box(x, -13, 72, 2, 2, 16, wood)
            }
            box(-10, -13, 86, 38, 2, 3, wood)
        }
        box(-44, 18, 5, 18, 30, 46, wall)
        winR(-25.4, 20, 5, 8, 28)
        win(-44, 48.6, 24, 5, 12, w)
        box(-44, 18, 51, 21, 33, 7, clay)
        box(-44, 18, 56, 17, 28, 2, rock)
        box(10, 14, 5, 11, 11, 15, rock)
        box(10, 14, 20, 8, 8, 0.6, water)
        lowWall(58, 20, 32, "v", 22)
        lowWall(-10, 50, 14, "u", 22)
        lowWall(47, 50, 14, "u", 22)
        if (n > 1) {
            for x in [8, 29] as [CGFloat] {
                box(x, 50, 0, 4, 4, 62, wood)
            }
            box(18.5, 50, 62, 17, 6, 6, clay)
            box(18.5, 51, 46, 5, 4, 10, lit)
            box(18.5, 51, 56, 1.5, 1.5, 6, wood)
        }
    }

    private func garland(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ w: CGFloat, _ n: CGFloat) {
        for i in stride(from: CGFloat(0), to: n, by: 1) {
            let t: CGFloat = (i / (n - 1))
            box(((x - w) + ((2 * w) * t)), y, (z - (sin((t * CGFloat.pi)) * 9)), 3.4, 1.4, 7, [clay, gold, linen, grape][Int(i.truncatingRemainder(dividingBy: 4))])
        }
    }

    private func cana(_ n: CGFloat) {
        if (n > 1) {
            four.flatHouse(40, -38, 0, 20, 19, 72)
        }
        four.flatHouse(-10, -24, 0, 34, 28, 60)
        if (n > 2) {
            box(-14, -28, 67, 24, 19, 34, wall)
            win(-22, -8.4, 76, 5, 14, lit)
            win(-2, -8.4, 76, 5, 14, lit)
            winR(10.6, -28, 76, 5, 14, lit)
            box(-14, -28, 101, 27, 22, 6, clay)
            for x in [-34, 6] as [CGFloat] {
                for y in [-44, -12] as [CGFloat] {
                    box(x, y, 107, 2, 2, 30, wood)
                }
            }
            box(-14, -28, 137, 27, 22, 7, leaf)
            for x in [-32, -14, 4] as [CGFloat] {
                box(x, -5, 127, 5, 3, 11, grape)
            }
        }
        garland(-10, 5.5, 54, 32, 11)
        if (n > 1) {
            four.flatHouse(-46, 28, 0, 18, 20, 52)
        }
        for (x, y) in [(-10, 14), (40, 14), (-10, 54)] as [(CGFloat, CGFloat)] {
            box(x, y, 0, 2.5, 2.5, 62, wood)
        }
        box(15, 34, 0, 22, 18, 1.5, clay)
        box(15, 34, 1.5, 17, 13, 0.6, gold)
        box(40, 54, 0, 2.5, 2.5, 62, wood)
        for i in stride(from: 0, to: 5, by: CGFloat(1)) {
            box((-9 + (i * 12)), 34, 62, 6, 23, 4, (i.truncatingRemainder(dividingBy: 2) != 0 ? linen : clay))
        }
        garland(15, 57.5, 58, 25, 8)
    }

    private func vines(_ n: CGFloat) {
        for y in [-42, 0, 42] as [CGFloat] {
            box(0, y, 0, 62, 8, 5, (E.woodLight, E.wood, E.woodLight))
            for x in [-56, -19, 19, 56] as [CGFloat] {
                box(x, y, 5, 2.6, 2.6, 54, wood)
            }
            for z in [28, 46] as [CGFloat] {
                box(0, y, z, 58, 1, 1.6, wood)
            }
            for (x, h) in [(-38, 0), (0, 6), (38, 2)] as [(CGFloat, CGFloat)] {
                box(x, y, 5, 3, 3, 24, dark)
                if (n > 1) {
                    box(x, y, 26, 17.5, 8, (30 + h), leaf)
                    box((x - 4), y, (56 + h), 10, 6, 7, leaf)
                    for (i, z) in [(-10, 28), (1, 36), (11, 27)] as [(CGFloat, CGFloat)] {
                        box((x + i), (y + 9), z, 4, 2, 10, grape)
                        box((x + i), (y + 9), (z - 4), 2, 1.5, 4, grape)
                    }
                } else {
                    box(x, y, 26, 9, 6, 14, leaf)
                    box((x + 5), y, 40, 6, 4, 8, leaf)
                }
            }
        }
    }

    private func disc(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat, _ r: CGFloat, _ t: CGFloat, _ c: Faces) {
        let k: CGFloat = 9
        for i in stride(from: 0, to: k, by: CGFloat(1)) {
            let m: CGFloat = ((((i + 0.5) / k) * 2) - 1)
            let w: CGFloat = (sqrt((1 - (m * m))) * r)
            box(x, y, (z + (((i * 2) * r) / k)), w, t, (((2 * r) / k) + 0.3), c)
        }
    }

    private func tomb(_ n: CGFloat) {
        box(0, -8, 0, 66, 50, 8, rock)
        box(-4, -16, 8, 56, 36, 66, rock)
        box(-14, -22, 74, 42, 28, 24, rock)
        box(-20, -28, 98, 26, 18, 14, rock)
        box(44, -14, 8, 16, 30, 38, rock)
        box(-54, -6, 8, 10, 30, 30, rock)
        for (x, y, z, a, b, h) in [(-24, -28, 112, 18, 12, 8), (20, -20, 74, 12, 16, 12), (44, -20, 46, 12, 16, 10)] as [(CGFloat, CGFloat, CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, z, a, b, h, leaf)
        }
        for (x, z, a, h) in [(-40, 40, 3, 34), (-34, 52, 2.5, 22), (32, 48, 3, 26)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, 20.6, z, a, 1, h, leaf)
        }
        box(-8, 20.5, 8, 20, 0.8, 48, wall)
        box(-8, 21, 8, 14, 0.8, 40, ((n > 1) ? lit : hole))
        if (n > 1) {
            box(-8, 21.6, 8, 14, 0.5, 7, flat(E.foam))
            box(-8, 21.6, 15, 6, 0.5, 4, linen)
        }
        box(8, 28, 8, 50, 6, 3, wall)
        disc(((n > 1) ? 34 : -8), 28, 11, 22, 4, flatTop)
        box(-46, 34, 8, 9, 6, 14, leaf)
        box(-46, 34, 22, 4, 4, 6, clay)
        box(-30, 36, 8, 5, 4, 10, leaf)
        box(-30, 36, 18, 4, 3, 5, gold)
    }

    private func upper(_ n: CGFloat) {
        let w: Faces = ((n > 1) ? lit : hole)
        if (n > 3) {
            four.flatHouse(-8, -60, 0, 15, 14, 74)
            four.flatHouse(-60, -8, 0, 14, 15, 62)
        }
        if (n > 2) {
            four.flatHouse(38, -46, 0, 17, 17, 56)
            four.flatHouse(-46, 38, 0, 17, 17, 50)
        }
        box(-12, -14, 0, 34, 30, 58, wall)
        win(-26, 16.6, 0, 7, 32)
        win(4, 16.6, 30, 5, 12, w)
        winR(22.6, -22, 30, 6, 13, w)
        box(-12, -14, 58, 38, 34, 7, clay)
        box(-12, -14, 64, 34, 30, 2, rock)
        box(-18, -20, 66, 26, 22, 46, wall)
        for x in [-32, -18, -4] as [CGFloat] {
            win(x, 2.6, 78, 4.5, 22, w)
        }
        for y in [-30, -12] as [CGFloat] {
            winR(8.6, y, 78, 4.5, 22, w)
        }
        box(-18, -20, 112, 30, 26, 7, clay)
        box(-18, -20, 118, 26, 22, 2, rock)
        if (n > 1) {
            for (x, y, h) in [(-34, -30, 20), (-14, -34, 26), (-30, -10, 24), (-6, -14, 19)] as [(CGFloat, CGFloat, CGFloat)] {
                box(x, y, 120, 4.5, 4.5, (h * 0.35), clay)
                box(x, y, (120 + (h * 0.35)), 3.2, 3.2, (h * 0.35), gold)
                box(x, y, (120 + (h * 0.7)), 1.5, 1.5, (h * 0.35), flat(E.goldShine))
            }
        }
        for i in stride(from: 0, to: 7, by: CGFloat(1)) {
            box(28, (22 - (i * 7)), 0, 5, 3.5, (9 + (i * 8.6)), rock)
        }
        if (n > 2) {
            four.flatHouse(8, 40, 0, 15, 14, 40)
            four.flatHouse(48, 2, 0, 14, 14, 42)
        }
        if (n > 3) {
            four.flatHouse(42, 42, 0, 17, 17, 54)
            four.flatHouse(-20, 58, 0, 13, 13, 36, door: true)
            for x in [62, 74] as [CGFloat] {
                box(x, 24, 0, 1.8, 1.8, 26, wood)
            }
            box(68, 20, 26, 9, 9, 3, clay)
        }
    }

    private func cargo() {
        box(0, 0, 0, 56, 18, 12, dark)
        box(0, 0, 12, 68, 23, 14, wood)
        box(0, 0, 26, 78, 26, 10, gold)
        box(0, 0, 36, 70, 20, 1, dark)
        box(-60, 0, 36, 18, 22, 18, wood)
        box(-60, 0, 54, 21, 25, 5, clay)
        box(-78, 0, 54, 4, 8, 26, gold)
        box(-26, -4, 37, 9, 9, 14, clay)
        box(28, -6, 37, 10, 9, 12, gold)
        box(26, -6, 49, 6, 6, 8, linen)
        box(4, -4, 37, 4, 4, 160, wood)
        box(4, 0, 76, 42, 3, 92, linen)
        for z in [92, 124] as [CGFloat] {
            box(4, 3.4, z, 42, 0.5, 14, grape)
        }
        box(4, 0, 168, 48, 5, 6, wood)
        box(68, 0, 36, 9, 15, 16, wood)
        box(78, 0, 46, 5, 6, 26, gold)
        for x in [-38, -14, 10, 34] as [CGFloat] {
            box(x, 26.5, 26, 5, 1, 6, hole)
        }
    }

    private func wreck() {
        box(4, 2, 0, 84, 38, 2.5, flat(E.foam))
        box(-50, -6, 2, 20, 15, 12, dark)
        box(-48, -6, 14, 25, 19, 14, wood)
        box(-50, -6, 28, 28, 22, 8, gold)
        box(-48, -6, 36, 22, 16, 1, dark)
        box(-60, -6, 37, 15, 18, 16, wood)
        box(-60, -6, 53, 18, 21, 5, clay)
        for (y, h) in [(-22, 20), (-10, 30), (2, 16)] as [(CGFloat, CGFloat)] {
            box(-20, y, 14, 4, 4, h, dark)
        }
        box(-34, -4, 36, 4, 4, 64, wood)
        box(12, 6, 10, 44, 3.5, 6, wood)
        box(10, 14, 3, 26, 14, 4, linen)
        box(10, 14, 7, 26, 4, 0.8, grape)
        for (y, h) in [(-12, 18), (0, 26), (12, 14)] as [(CGFloat, CGFloat)] {
            box(28, (y - 2), 3, 4, 4, h, dark)
        }
        box(52, -4, 2, 20, 17, 12, wood)
        box(54, -4, 14, 24, 20, 7, gold)
        box(52, -4, 21, 18, 14, 1, dark)
        box(74, -4, 21, 5, 8, 22, wood)
        for (x, y, a, b) in [(-10, 34, 14, 3), (34, 32, 3, 12), (58, 30, 13, 3), (-52, 30, 12, 3), (-22, 26, 3, 9)] as [(CGFloat, CGFloat, CGFloat, CGFloat)] {
            box(x, y, 2.5, a, b, 3.5, woodL)
        }
        box(-2, -24, 2, 14, 10, 18, rock)
        box(8, -20, 2, 8, 8, 10, rock)
        box(14, 36, 2.5, 7, 7, 11, clay)
    }
}
