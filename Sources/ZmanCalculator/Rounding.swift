import Foundation

public let chabadRoundingRules: [ZmanKey: RoundingMode] = [
    .alotHashachar: .floor,
    .misheyakir: .ceil,
    .hanetz: .nearest,
    .sofZmanShema: .floor,
    .sofZmanTefillah: .floor,
    .sofZmanBiurChametz: .floor,
    .chatzotHayom: .floor,
    .minchahGedolah: .ceil,
    .minchahKetanah: .ceil,
    .plagHaminchah: .ceil,
    .candleLighting: .floor,
    .shkiah: .nearest,
    .tzeitHakochavim: .ceil,
    .shabbatEnds: .ceil,
    .chatzotHalailah: .floor,
]

/// Round a Date to a whole minute via UTC epoch milliseconds so DST transitions
/// never distort wall-clock arithmetic and half-minute boundaries match JS Math.round.
public func roundToMinute(_ date: Date?, mode: RoundingMode) -> Date? {
    guard let date else { return nil }
    let ms = date.timeIntervalSince1970 * 1000.0
    let msPerMinute = 60_000.0

    let roundedMs: Double
    switch mode {
    case .floor:
        roundedMs = floor(ms / msPerMinute) * msPerMinute
    case .ceil:
        roundedMs = ceil(ms / msPerMinute) * msPerMinute
    case .nearest:
        roundedMs = floor((ms + 30_000.0) / msPerMinute) * msPerMinute
    }

    return Date(timeIntervalSince1970: roundedMs / 1000.0)
}
