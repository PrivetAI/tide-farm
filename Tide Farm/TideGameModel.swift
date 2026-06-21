import SwiftUI
import Combine

// MARK: - Tide phase math

enum TidePhase {
    // Continuous sine over a cycle. We expose helpers for readable UI.
    static let cycleSeconds: Double = 120.0 // one full ebb+flow ~ 2 minutes

    // tideLevel in 0...1 where 1 = high tide, 0 = low tide.
    static func level(at t: Double) -> Double {
        let phase = (t.truncatingRemainder(dividingBy: cycleSeconds)) / cycleSeconds
        // sine shifted so it starts mid-rising
        return (sin(phase * 2 * Double.pi - Double.pi / 2) + 1) / 2
    }

    // Yield multiplier following the tide. Beds produce more near high tide,
    // but never zero — keeps it satisfying, not punishing. Range ~0.55 ... 1.45
    static func yieldMultiplier(level: Double) -> Double {
        return 0.55 + level * 0.9
    }

    // average yield multiplier over a full cycle (for offline / Brine-per-sec display)
    static let averageYieldMultiplier: Double = 1.0 // mean of 0.55..1.45 over sine ≈ 1.0

    static func isLow(level: Double) -> Bool { level < 0.32 }
    static func isHigh(level: Double) -> Bool { level > 0.68 }

    static func phaseName(level: Double, rising: Bool) -> String {
        if level > 0.85 { return "High Tide" }
        if level < 0.15 { return "Low Tide" }
        return rising ? "Flood Tide" : "Ebb Tide"
    }
}

// MARK: - Bed definitions (static catalog)

struct BedDef: Identifiable {
    let id: Int
    let name: String
    let blurb: String
    let baseCost: Double
    let baseYield: Double      // brine per second at one bed, before multipliers
    let costGrowth: Double     // per owned

    static let all: [BedDef] = [
        BedDef(id: 0, name: "Kelp Bed",      blurb: "Swaying ribbons of green.",        baseCost: 15,        baseYield: 0.12,   costGrowth: 1.15),
        BedDef(id: 1, name: "Clam Bed",      blurb: "Buried filterers of the flats.",   baseCost: 120,       baseYield: 0.9,    costGrowth: 1.15),
        BedDef(id: 2, name: "Oyster Reef",   blurb: "Crusted ridges at the waterline.", baseCost: 1_400,     baseYield: 7.0,    costGrowth: 1.15),
        BedDef(id: 3, name: "Mussel Rope",   blurb: "Hanging lines in the current.",    baseCost: 18_000,    baseYield: 52.0,   costGrowth: 1.15),
        BedDef(id: 4, name: "Pearl Lagoon",  blurb: "Still water that hides treasure.", baseCost: 240_000,   baseYield: 380.0,  costGrowth: 1.15),
        BedDef(id: 5, name: "Salt Marsh",    blurb: "Grasses that drink the brine.",    baseCost: 3_600_000, baseYield: 2_900.0, costGrowth: 1.15),
        BedDef(id: 6, name: "Tide Pool",     blurb: "A mirror world between rocks.",    baseCost: 58_000_000, baseYield: 24_000.0, costGrowth: 1.15),
        BedDef(id: 7, name: "Coral Shelf",   blurb: "Ancient living architecture.",     baseCost: 1_000_000_000, baseYield: 210_000.0, costGrowth: 1.15)
    ]
}

// MARK: - Upgrade definitions

struct UpgradeDef: Identifiable {
    enum Kind {
        case globalYield(Double)     // multiply all yield
        case bedYield(bed: Int, mult: Double)
        case tideEfficiency(Double)  // raise the low end of tide multiplier (smoother income)
        case tapPower(Double)        // multiply tap burst
    }
    let id: Int
    let name: String
    let blurb: String
    let cost: Double
    let kind: Kind

    static let all: [UpgradeDef] = [
        UpgradeDef(id: 0, name: "Morning Dew",     blurb: "All beds yield +50%.",            cost: 500,          kind: .globalYield(1.5)),
        UpgradeDef(id: 1, name: "Kelp Combs",      blurb: "Kelp Beds yield x3.",             cost: 1_200,        kind: .bedYield(bed: 0, mult: 3.0)),
        UpgradeDef(id: 2, name: "Tide Channels",   blurb: "Smoother flow: tide efficiency +.",cost: 4_000,       kind: .tideEfficiency(0.12)),
        UpgradeDef(id: 3, name: "Clam Rakes",      blurb: "Clam Beds yield x3.",             cost: 9_000,        kind: .bedYield(bed: 1, mult: 3.0)),
        UpgradeDef(id: 4, name: "Strong Hands",    blurb: "Tap burst x3.",                   cost: 16_000,       kind: .tapPower(3.0)),
        UpgradeDef(id: 5, name: "Salt Wind",       blurb: "All beds yield +75%.",            cost: 45_000,       kind: .globalYield(1.75)),
        UpgradeDef(id: 6, name: "Oyster Knives",   blurb: "Oyster Reefs yield x3.",          cost: 90_000,       kind: .bedYield(bed: 2, mult: 3.0)),
        UpgradeDef(id: 7, name: "Moon Pull",       blurb: "Smoother flow: tide efficiency +.",cost: 220_000,     kind: .tideEfficiency(0.12)),
        UpgradeDef(id: 8, name: "Rope Winches",    blurb: "Mussel Ropes yield x3.",          cost: 600_000,      kind: .bedYield(bed: 3, mult: 3.0)),
        UpgradeDef(id: 9, name: "Spring Tides",    blurb: "All beds yield +100%.",           cost: 1_800_000,    kind: .globalYield(2.0)),
        UpgradeDef(id: 10, name: "Pearl Divers",   blurb: "Pearl Lagoons yield x3.",         cost: 6_500_000,    kind: .bedYield(bed: 4, mult: 3.0)),
        UpgradeDef(id: 11, name: "Iron Grip",      blurb: "Tap burst x4.",                   cost: 14_000_000,   kind: .tapPower(4.0)),
        UpgradeDef(id: 12, name: "Marsh Drains",   blurb: "Salt Marshes yield x3.",          cost: 60_000_000,   kind: .bedYield(bed: 5, mult: 3.0)),
        UpgradeDef(id: 13, name: "Harvest Moon",   blurb: "All beds yield +150%.",           cost: 250_000_000,  kind: .globalYield(2.5)),
        UpgradeDef(id: 14, name: "Pool Mirrors",   blurb: "Tide Pools yield x3.",            cost: 1_200_000_000, kind: .bedYield(bed: 6, mult: 3.0)),
        UpgradeDef(id: 15, name: "Coral Tending",  blurb: "Coral Shelves yield x3.",         cost: 30_000_000_000, kind: .bedYield(bed: 7, mult: 3.0))
    ]
}

// MARK: - Milestones

struct MilestoneDef: Identifiable {
    let id: Int
    let title: String
    let detail: String
    let isReached: (TideGameModel) -> Bool

    static let all: [MilestoneDef] = [
        MilestoneDef(id: 0, title: "First Harvest", detail: "Earn your first 100 Brine.") { $0.totalBrineEarned >= 100 },
        MilestoneDef(id: 1, title: "Tide Watcher", detail: "Own 10 beds in total.") { $0.totalBedsOwned >= 10 },
        MilestoneDef(id: 2, title: "Reef Keeper", detail: "Own an Oyster Reef.") { ($0.counts[safe: 2] ?? 0) >= 1 },
        MilestoneDef(id: 3, title: "Brine Baron", detail: "Hold 1M Brine at once.") { $0.peakBrine >= 1_000_000 },
        MilestoneDef(id: 4, title: "Lagoon Found", detail: "Own a Pearl Lagoon.") { ($0.counts[safe: 4] ?? 0) >= 1 },
        MilestoneDef(id: 5, title: "Hand Harvester", detail: "Tap-harvest 500 times.") { $0.totalTaps >= 500 },
        MilestoneDef(id: 6, title: "Season Turns", detail: "Complete a Seasonal Migration.") { $0.migrations >= 1 },
        MilestoneDef(id: 7, title: "Pearl Diver", detail: "Hold 10 Pearls.") { $0.pearls >= 10 },
        MilestoneDef(id: 8, title: "Coast Master", detail: "Own a Coral Shelf.") { ($0.counts[safe: 7] ?? 0) >= 1 }
    ]
}

extension Array {
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Persistable save

struct TideSaveData: Codable {
    var brine: Double = 0
    var counts: [Int] = Array(repeating: 0, count: 8)
    var purchasedUpgrades: [Int] = []
    var pearls: Double = 0
    var migrations: Int = 0
    var totalBrineEarned: Double = 0
    var peakBrine: Double = 0
    var totalTaps: Int = 0
    var lastActive: Double = 0      // timeIntervalSince1970
    var tideClock: Double = 0       // accumulated tide time
    var hasSeenIntro: Bool = false
}

// MARK: - Game model

final class TideGameModel: ObservableObject {
    // Live state (published)
    @Published var brine: Double = 0
    @Published var counts: [Int] = Array(repeating: 0, count: 8)
    @Published var purchasedUpgrades: Set<Int> = []
    @Published var pearls: Double = 0
    @Published var migrations: Int = 0

    // Stats
    @Published var totalBrineEarned: Double = 0
    @Published var peakBrine: Double = 0
    @Published var totalTaps: Int = 0

    // Tide (value-type fields so subviews redraw)
    @Published var tideClock: Double = 0
    @Published var tideLevel: Double = 0.5
    @Published var tideRising: Bool = true

    // Offline summary
    @Published var offlineSummary: TideOfflineSummary? = nil

    private var lastActive: Double = Date().timeIntervalSince1970
    private(set) var hasSeenIntro: Bool = false

    private var timer: AnyCancellable?
    private var lastTick: Date = Date()
    private var saveThrottle: Date = .distantPast

    private let saveKey = "tideFarmSave.v1"

    // Prestige unlock threshold (lifetime brine earned)
    let prestigeUnlock: Double = 1_000_000

    init() {
        load()
        recomputeTide()
        start()
    }

    // MARK: Derived economy values

    var globalMultiplier: Double {
        var m = 1.0
        for u in UpgradeDef.all where purchasedUpgrades.contains(u.id) {
            if case let .globalYield(v) = u.kind { m *= v }
        }
        return m
    }

    func bedMultiplier(_ bed: Int) -> Double {
        var m = 1.0
        for u in UpgradeDef.all where purchasedUpgrades.contains(u.id) {
            if case let .bedYield(b, v) = u.kind, b == bed { m *= v }
        }
        return m
    }

    var tapMultiplier: Double {
        var m = 1.0
        for u in UpgradeDef.all where purchasedUpgrades.contains(u.id) {
            if case let .tapPower(v) = u.kind { m *= v }
        }
        return m
    }

    // tide efficiency raises the floor of the tide multiplier (smoother, kinder income)
    var tideEfficiencyBonus: Double {
        var b = 0.0
        for u in UpgradeDef.all where purchasedUpgrades.contains(u.id) {
            if case let .tideEfficiency(v) = u.kind { b += v }
        }
        return min(b, 0.4) // capped so it never makes tide irrelevant or explosive
    }

    // Pearl prestige bonus: gentle, bounded snowball.
    // Each pearl adds 3% permanent yield (additive), so 100 pearls = x4, not exponential.
    var pearlMultiplier: Double {
        return 1.0 + pearls * 0.03
    }

    // Base brine/sec ignoring the live tide oscillation (uses average tide = 1.0)
    var baseBrinePerSecond: Double {
        var total = 0.0
        for def in BedDef.all {
            let n = counts[safe: def.id] ?? 0
            if n == 0 { continue }
            total += Double(n) * def.baseYield * bedMultiplier(def.id)
        }
        total *= globalMultiplier * pearlMultiplier
        return total
    }

    // Effective tide multiplier right now, with efficiency floor raised.
    func effectiveTideMultiplier(level: Double) -> Double {
        let raw = TidePhase.yieldMultiplier(level: level)   // 0.55 ... 1.45
        let floor = 0.55 + tideEfficiencyBonus              // raise the low end
        return max(floor, raw)
    }

    // Brine/sec at this instant (what player sees pulse)
    var currentBrinePerSecond: Double {
        baseBrinePerSecond * effectiveTideMultiplier(level: tideLevel)
    }

    func costFor(bed: Int) -> Double {
        guard let def = BedDef.all[safe: bed] else { return .infinity }
        let owned = counts[safe: bed] ?? 0
        return def.baseCost * pow(def.costGrowth, Double(owned))
    }

    func upgradeAvailable(_ id: Int) -> Bool {
        return !purchasedUpgrades.contains(id)
    }

    var totalBedsOwned: Int { counts.reduce(0, +) }

    // Pearls earned on a migration: scales with lifetime brine progress, bounded by sqrt.
    func pendingPearls() -> Double {
        let progress = totalBrineEarned / prestigeUnlock
        if progress < 1 { return 0 }
        // sqrt growth keeps it from snowballing; +1 per doubling-ish
        let p = floor(sqrt(progress) * 1.5)
        return max(0, p) - pearls // only NEW pearls beyond current holding... see canMigrate
    }

    // total pearls this run would grant (not subtracting holdings)
    func pearlsFromMigration() -> Double {
        let progress = totalBrineEarned / prestigeUnlock
        if progress < 1 { return 0 }
        return floor(sqrt(progress) * 1.5)
    }

    var canMigrate: Bool { totalBrineEarned >= prestigeUnlock && pearlsFromMigration() > pearls }

    // MARK: Actions

    func buyBed(_ bed: Int) {
        let cost = costFor(bed: bed)
        guard brine >= cost else { return }
        brine -= cost
        counts[bed] += 1
        scheduleSave()
        objectWillChange.send()
    }

    func buyMaxBed(_ bed: Int) {
        var bought = 0
        while bought < 1000 {
            let cost = costFor(bed: bed)
            if brine < cost { break }
            brine -= cost
            counts[bed] += 1
            bought += 1
        }
        if bought > 0 { scheduleSave() }
    }

    func buyUpgrade(_ id: Int) {
        guard let def = UpgradeDef.all[safe: id] else { return }
        guard !purchasedUpgrades.contains(id), brine >= def.cost else { return }
        brine -= def.cost
        purchasedUpgrades.insert(id)
        scheduleSave()
    }

    // Tap an exposed bed at low tide for a Brine burst. Genuinely makes Brine -> label "+Brine".
    func tapHarvest() -> Double {
        // burst = a few seconds of base production, boosted near low tide (beds exposed)
        let exposure = 1.0 - tideLevel // more exposed at low tide
        let base = max(1.0, baseBrinePerSecond * 2.0)
        let burst = base * (0.5 + exposure) * tapMultiplier
        brine += burst
        totalBrineEarned += burst
        peakBrine = max(peakBrine, brine)
        totalTaps += 1
        scheduleSave()
        return burst
    }

    func migrate() {
        guard canMigrate else { return }
        let newTotal = pearlsFromMigration()
        pearls = newTotal
        migrations += 1
        // reset run state (keep pearls, migrations, lifetime stats, taps)
        brine = 0
        counts = Array(repeating: 0, count: 8)
        purchasedUpgrades = []
        tideClock = 0
        recomputeTide()
        peakBrine = max(peakBrine, 0)
        save()
        objectWillChange.send()
    }

    func markIntroSeen() {
        hasSeenIntro = true
        scheduleSave()
    }

    func fullReset() {
        brine = 0
        counts = Array(repeating: 0, count: 8)
        purchasedUpgrades = []
        pearls = 0
        migrations = 0
        totalBrineEarned = 0
        peakBrine = 0
        totalTaps = 0
        tideClock = 0
        hasSeenIntro = false
        offlineSummary = nil
        recomputeTide()
        save()
        objectWillChange.send()
    }

    func dismissOfflineSummary() { offlineSummary = nil }

    // MARK: Tick loop

    private func start() {
        lastTick = Date()
        timer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    private func tick() {
        let now = Date()
        let dt = min(1.0, now.timeIntervalSince(lastTick))
        lastTick = now

        tideClock += dt
        recomputeTide()

        let gain = baseBrinePerSecond * effectiveTideMultiplier(level: tideLevel) * dt
        if gain > 0 {
            brine += gain
            totalBrineEarned += gain
            peakBrine = max(peakBrine, brine)
        }
    }

    private func recomputeTide() {
        let prev = tideLevel
        tideLevel = TidePhase.level(at: tideClock)
        tideRising = tideLevel >= prev
    }

    // MARK: Lifecycle (scenePhase)

    func handleBackground() {
        lastActive = Date().timeIntervalSince1970
        save() // persist immediately
    }

    func handleForeground() {
        creditOfflineEarnings()
        save() // persist immediately so a crash can't re-credit the same window
    }

    private func creditOfflineEarnings() {
        let now = Date().timeIntervalSince1970
        let elapsed = now - lastActive
        guard elapsed > 5 else { return } // ignore tiny gaps
        let capped = min(elapsed, 8 * 3600) // cap 8h

        // advance the tide clock so the gauge resumes correctly
        let prevClock = tideClock
        tideClock += capped
        recomputeTide()

        // average production over the elapsed window = baseBrinePerSecond * averageTideMult
        let avgTide = max(TidePhase.averageYieldMultiplier, 0.55 + tideEfficiencyBonus * 0.5)
        let earned = baseBrinePerSecond * avgTide * capped

        if earned > 0 {
            brine += earned
            totalBrineEarned += earned
            peakBrine = max(peakBrine, brine)
            offlineSummary = TideOfflineSummary(seconds: capped, brine: earned)
        }
        _ = prevClock
        lastActive = now
    }

    // MARK: Persistence

    private func scheduleSave() {
        let now = Date()
        if now.timeIntervalSince(saveThrottle) > 4 {
            saveThrottle = now
            save()
        }
    }

    func save() {
        var data = TideSaveData()
        data.brine = brine
        data.counts = counts
        data.purchasedUpgrades = Array(purchasedUpgrades)
        data.pearls = pearls
        data.migrations = migrations
        data.totalBrineEarned = totalBrineEarned
        data.peakBrine = peakBrine
        data.totalTaps = totalTaps
        data.lastActive = lastActive
        data.tideClock = tideClock
        data.hasSeenIntro = hasSeenIntro
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func load() {
        guard let raw = UserDefaults.standard.data(forKey: saveKey),
              let data = try? JSONDecoder().decode(TideSaveData.self, from: raw) else {
            lastActive = Date().timeIntervalSince1970
            return
        }
        brine = data.brine
        counts = data.counts.count == 8 ? data.counts : Array(repeating: 0, count: 8)
        purchasedUpgrades = Set(data.purchasedUpgrades)
        pearls = data.pearls
        migrations = data.migrations
        totalBrineEarned = data.totalBrineEarned
        peakBrine = data.peakBrine
        totalTaps = data.totalTaps
        lastActive = data.lastActive > 0 ? data.lastActive : Date().timeIntervalSince1970
        tideClock = data.tideClock
        hasSeenIntro = data.hasSeenIntro
    }
}

struct TideOfflineSummary {
    let seconds: Double
    let brine: Double

    var durationText: String {
        let s = Int(seconds)
        let h = s / 3600
        let m = (s % 3600) / 60
        let sec = s % 60
        if h > 0 { return "\(h)h \(m)m" }
        if m > 0 { return "\(m)m \(sec)s" }
        return "\(sec)s"
    }
}
