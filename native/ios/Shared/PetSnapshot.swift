import Foundation

enum PetWidgetConfig {
    static let kind = "YuFriendPetWidget"
    static let filename = "pet-widget.json"
    static var appGroup: String? {
        Bundle.main.object(forInfoDictionaryKey: "YuFriendAppGroup") as? String
    }
    static var sharedURL: URL? {
        guard let group = appGroup else { return nil }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
            .appendingPathComponent(filename)
    }
}

enum PetNeed: String, CaseIterable, Codable {
    case fullness, energy, hygiene, play, contact

    var title: String {
        switch self {
        case .fullness: return "Sytość"
        case .energy: return "Energia"
        case .hygiene: return "Czystość"
        case .play: return "Zabawa"
        case .contact: return "Bliskość"
        }
    }
    var suggestion: String {
        switch self {
        case .fullness: return "Pora na jedzenie"
        case .energy: return "Czas na drzemkę"
        case .hygiene: return "Przyda się czesanie"
        case .play: return "Chwila zabawy?"
        case .contact: return "Pora na głaskanie"
        }
    }
    var symbol: String {
        switch self {
        case .fullness: return "fork.knife"
        case .energy: return "moon.fill"
        case .hygiene: return "sparkles"
        case .play: return "tennisball.fill"
        case .contact: return "heart.fill"
        }
    }
    var hourlyLoss: Double {
        switch self {
        case .fullness, .play: return 7
        case .energy, .contact: return 5
        case .hygiene: return 3
        }
    }
}

struct PetEmotion: Codable, Equatable {
    var parts: [String: Double]?
    var joy: Double?
    var lonely: Double?
    var awake: Double?
    var at: Double?
    var zone: Double?
    var offset: Double?
    var awake_until: Double?
    var pause_until: Double?
    var settling_left: Double?
    var isEmpty: Bool { parts == nil && joy == nil && lonely == nil && awake == nil && at == nil && zone == nil && offset == nil && awake_until == nil && pause_until == nil && settling_left == nil }
    var isValid: Bool {
        guard let parts, let joy, let lonely, let awake, let at else { return false }
        return [zone, offset, awake_until, pause_until].allSatisfy { $0?.isFinite ?? true }
            && (0...EmotionRules.settlingSeconds).contains(settling_left ?? 0)
            && abs(zone ?? 0) <= 86400 && (-30...180).contains(offset ?? 0)
            && joy.isFinite && (0...EmotionRules.joyLimit).contains(joy) && lonely.isFinite && (0...EmotionRules.longingLimit).contains(lonely)
            && awake.isFinite && awake >= 0 && at.isFinite && at >= 0 && parts.count == 5
            && PetNeed.allCases.allSatisfy { parts[$0.rawValue].map { $0.isFinite && (0...100).contains($0) } ?? false }
    }
}

struct PetCareEpisode: Codable, Equatable {
    let kind: String
    let until: Double
    let stage: Int
    var fromAbsence: Bool? = nil
    var helping: Bool? = nil
    var sickAfter: Double? = nil
    private enum CodingKeys: String, CodingKey {
        case kind, until, stage, helping
        case fromAbsence = "from_absence"
        case sickAfter = "sick_after"
    }

    var isValid: Bool {
        guard sickAfter.map({ $0.isFinite && $0 >= 0 }) ?? true, until.isFinite, until >= 0, fromAbsence == nil || kind == "sad" else { return false }
        switch kind {
        case "": return until == 0 && stage == 0
        case "sad": return (0...1).contains(stage)
        case "weak": return (0...2).contains(stage)
        case "sick": return (stage == 0 && until == 0) || (stage == 1 && until > 0)
        default: return false
        }
    }

    func active(at date: Date) -> PetCareEpisode? {
        if kind == "sick" && stage == 0 { return self }
        return !kind.isEmpty && date.timeIntervalSince1970 < until ? self : nil
    }
}

/// A separate, read-only widget contract. The widget never writes the game save.
struct PetSnapshot: Codable, Equatable {
    let version: Int
    let petID: String
    let name: String
    let savedAt: Double
    let needs: [String: Double]
    let resting: Bool
    let sociability: Double
    let mood: String
    var outingDay: Int? = nil
    var yardMess: Bool? = nil
    var rhythmOffset: Int? = nil
    var awakeUntil: Double? = nil
    var manualLeft: Double? = nil
    var emotion: PetEmotion? = nil
    var careEpisode: PetCareEpisode? = nil
    var fatigue: Double? = nil

    var isValid: Bool {
        (fatigue.map { $0.isFinite && $0 >= 0 } ?? true) && (manualLeft.map { (0...110).contains($0) } ?? true) && (careEpisode?.isValid ?? true) && (emotion == nil || emotion!.isValid) && version == 1 && (rhythmOffset == nil || (-30...180).contains(rhythmOffset!)) &&
        (awakeUntil == nil || (awakeUntil!.isFinite && awakeUntil! >= 0)) && (outingDay == nil || outingDay! >= -1) && !petID.isEmpty && petID.count <= 200 &&
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && name.count <= 100 &&
        savedAt.isFinite && savedAt >= 0 && sociability.isFinite && (0...1).contains(sociability) &&
        Self.moods[mood] != nil && PetNeed.allCases.allSatisfy {
            guard let value = needs[$0.rawValue] else { return false }
            return value.isFinite && (0...100).contains(value)
        }
    }

    static let moods = ["calm": "Spokojny dzień", "playful": "Ochota na psoty",
                        "cuddly": "Blisko Ciebie", "sleepy": "Senny dzień", "curious": "Czas na odkrycia"]
    static let maxOffline: TimeInterval = 8 * 3600

    func widgetTimelineDates(from now: Date) -> [Date] {
        var dates = (0...32).map { now.addingTimeInterval(Double($0) * 900) }
        if resting, let manualLeft {
            let wake = Date(timeIntervalSince1970: savedAt + manualLeft)
            if wake > now && !dates.contains(wake) { dates.append(wake); dates.sort() }
        }
        if let care = careEpisode?.active(at: now), care.until > now.timeIntervalSince1970 {
            let end = Date(timeIntervalSince1970: care.until)
            if end < now.addingTimeInterval(Self.maxOffline), !dates.contains(end) {
                dates.append(end)
                dates.sort()
            }
        }
        return dates
    }

    static func read(from url: URL) -> PetSnapshot? {
        guard let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= 16_384,
              let data = try? Data(contentsOf: url),
              let snapshot = try? JSONDecoder().decode(Self.self, from: data), snapshot.isValid else { return nil }
        return snapshot
    }

    /// Decode and validate the stable widget fields; ignore additive game fields in v4+.
    static func fromGameSave(_ data: Data) -> PetSnapshot? {
        struct Save: Decodable {
            struct Pet: Decodable {
                struct Traits: Decodable { let sociability: Double }
                struct Life: Decodable { let mood: String }
                struct Yard: Decodable { let outday: Int; let mess: Bool? }
                struct Rhythm: Decodable { let offset_minutes: Int; let awake_until: Double?; let manual_left: Double? }
                let emotion: PetEmotion?
                let care_episode: PetCareEpisode?
                let fatigue: Double?
                let rhythm: Rhythm?
                let yard_routines: Yard?
                let pet_id: String
                let pet_name: String
                let last_seen_at: Double
                let needs: [String: Double]
                let resting: Bool
                let traits: Traits
                let life: Life
            }
            let schema_version: Int
            let pet: Pet
        }
        guard data.count <= 1_048_576,
              let save = try? JSONDecoder().decode(Save.self, from: data), save.schema_version >= 4 else { return nil }
        let pet = save.pet
        let result = Self(version: 1, petID: pet.pet_id, name: pet.pet_name, savedAt: pet.last_seen_at,
                          needs: pet.needs, resting: pet.resting, sociability: pet.traits.sociability, mood: pet.life.mood,
                          outingDay: pet.yard_routines?.outday, yardMess: pet.yard_routines?.mess,
                          rhythmOffset: save.schema_version >= 17 ? pet.rhythm?.offset_minutes : nil,
                          awakeUntil: save.schema_version >= 17 ? pet.rhythm?.awake_until : nil,
                          manualLeft: pet.rhythm?.manual_left,
                          emotion: pet.emotion?.isEmpty == true ? nil : pet.emotion, careEpisode: pet.care_episode, fatigue: pet.fatigue)
        return result.isValid ? result : nil
    }

    /// Mirrors NeedsSystem.advance(..., offline: true), including the wake threshold.
    func projected(at date: Date, calendar: Calendar = .current) -> PetStatus {
        if rhythmOffset != nil { return projectedRhythm(at: date, calendar: calendar) }
        let elapsed = min(Self.maxOffline, max(0, date.timeIntervalSince1970 - savedAt))
        var values = needs
        var sleeping = resting
        func advance(_ seconds: Double) {
            guard seconds > 0 else { return }
            for need in PetNeed.allCases {
                var rate = need.hourlyLoss
                if need == .contact { rate *= 0.7 + sociability * 0.6 }
                if need == .energy && sleeping { rate -= 18 }
                values[need.rawValue] = min(100, max(15, values[need.rawValue, default: 0] - rate * seconds / 3600))
            }
        }
        if sleeping && elapsed > 0 {
            let sleepTime = min(elapsed, max(0, (85 - values["energy", default: 0]) / 13 * 3600))
            advance(sleepTime)
            if values["energy", default: 0] >= 85 - 0.001 { sleeping = false }
            advance(elapsed - sleepTime)
        } else {
            advance(elapsed)
        }
        return PetStatus(snapshot: self, needs: values, resting: sleeping,
                         stale: date.timeIntervalSince1970 - savedAt >= Self.maxOffline, emotionLabel: emotionalLabel(at: date, calendar: calendar, energy: values["energy"] ?? 0),
                         care: projectedCare(at: date), longReturn: longReturn(at: date, calendar: calendar), fatigue: max(0, (fatigue ?? 0) - elapsed * (resting ? 0.35 : 0.08)))
    }

    static let wakeHours = [6, 9, 12, 15, 18, 21]

    func sleeping(atLocal time: Double) -> Bool {
        let shifted = time - Double(rhythmOffset ?? 0) * 60
        let hour = Int(floor(shifted / 3600)).quotientAndRemainder(dividingBy: 24).remainder
        return !Self.wakeHours.contains((hour + 24) % 24) && time >= (awakeUntil ?? 0)
    }

    private func projectedRhythm(at date: Date, calendar: Calendar) -> PetStatus {
        let now = date.timeIntervalSince1970
        let zone = Double(calendar.timeZone.secondsFromGMT(for: date))
        var cursor = min(now, savedAt) + zone
        var remaining = min(Self.maxOffline, max(0, now - savedAt))
        var values = needs
        var nap = resting ? manualLeft ?? 0 : 0
        var tired = fatigue ?? 0
        let offset = Double(rhythmOffset ?? 0) * 60
        while remaining > 0.000001 {
            var boundary = (floor((cursor - offset) / 3600) + 1) * 3600 + offset
            if let awakeUntil, awakeUntil > cursor { boundary = min(boundary, awakeUntil) }
            let asleep = sleeping(atLocal: cursor)
            if asleep { nap = 0 }
            if nap > 0.000001 { boundary = min(boundary, cursor + nap) }
            let step = min(remaining, max(0.000001, boundary - cursor))
            for need in PetNeed.allCases {
                var rate = need.hourlyLoss
                if asleep { rate = need == .energy ? -13 : rate * 0.35 }
                else if nap > 0.000001 && need == .energy { rate -= 0.8 * 3600 }
                if need == .contact { rate *= 0.7 + sociability * 0.6 }
                values[need.rawValue] = min(100, max(15, values[need.rawValue, default: 0] - rate * step / 3600))
            }
            tired = max(0, tired - step * (asleep || nap > 0.000001 ? 0.35 : 0.08))
            nap = max(0, nap - step)
            cursor += step
            remaining -= step
        }
        let hour = (Int(floor((now + zone - offset) / 3600)) % 24 + 24) % 24
        return PetStatus(snapshot: self, needs: values, resting: sleeping(atLocal: now + zone) || nap > 0.000001,
                         stale: now - savedAt >= Self.maxOffline, emotionLabel: emotionalLabel(at: date, calendar: calendar, energy: values["energy"] ?? 0),
                         quietHours: !(6..<19).contains(hour), care: projectedCare(at: date),
                         longReturn: longReturn(at: date, calendar: calendar), fatigue: tired)
    }

    private func awake(since: Double, at date: Date, calendar: Calendar, emotion: PetEmotion) -> Double {
        let now = date.timeIntervalSince1970
        let zone = emotion.zone ?? Double(calendar.timeZone.secondsFromGMT(for: date))
        let start = min(now, max(since, emotion.pause_until ?? 0)) + zone
        let end = now + zone
        func scheduled(_ from: Double, _ to: Double) -> Double {
            let offset = (emotion.offset ?? Double(rhythmOffset ?? 0)) * 60
            func integral(_ time: Double) -> Double {
                let shifted = time - offset
                let day = floor(shifted / 86400)
                let remainder = shifted - day * 86400
                return day * 21600 + Self.wakeHours.reduce(0.0) { $0 + min(3600, max(0, remainder - Double($1) * 3600)) }
            }
            return max(0, integral(to) - integral(from))
        }
        var elapsed = scheduled(start, end)
        if let until = emotion.awake_until ?? awakeUntil, until > start {
            let finish = min(end, until)
            elapsed += finish - start - scheduled(start, finish)
        }
        return elapsed
    }

    private func projectedCare(at date: Date) -> PetCareEpisode? {
        guard let current = careEpisode?.active(at: date) else { return nil }
        if current.fromAbsence == true && current.helping != true { return nil }
        return current
    }

    private func longReturn(at date: Date, calendar: Calendar) -> Bool {
        guard let emotion, emotion.isValid, let at = emotion.at else { return false }
        return awake(since: max(at, savedAt), at: date, calendar: calendar, emotion: emotion) >= EmotionRules.sadAfter
    }

    func emotionalLabel(at date: Date, calendar: Calendar = .current) -> String? {
        projected(at: date, calendar: calendar).emotionLabel
    }

    private func emotionalLabel(at date: Date, calendar: Calendar, energy: Double) -> String? {
        guard let emotion, emotion.isValid, var parts = emotion.parts, let at = emotion.at else { return nil }
        parts["energy"] = max(parts["energy"] ?? 0, energy)
        let elapsed = awake(since: at, at: date, calendar: calendar, emotion: emotion)
        let lonely = min(EmotionRules.longingLimit, emotion.lonely! + elapsed)
        var ceiling = lonely < EmotionRules.contentAfter ? 100.0 : (lonely < EmotionRules.longingAfter ? 74.0 : 54.0)
        let remaining = (emotion.settling_left ?? 0) - elapsed
        if remaining > 0 { ceiling = min(ceiling, 75 - 17 * remaining / EmotionRules.settlingSeconds) }
        let weights = EmotionRules.weights
        let score = min(ceiling, weights.reduce(emotion.joy! * pow(0.5, elapsed / EmotionRules.joyHalfLife)) { $0 + parts[$1.key, default: 0] * $1.value })
        if lonely >= EmotionRules.longingAfter { return "Stęskniona" }
        return score >= 75 ? "Radosna" : (score >= 55 ? "Zadowolona" : "Markotna")
    }

    static let example = Self(version: 1, petID: "preview", name: "Gloria", savedAt: 0,
                              needs: ["fullness": 27, "energy": 76, "hygiene": 85, "play": 42, "contact": 65],
                              resting: false, sociability: 0.5, mood: "calm")
}

struct PetStatus {
    let snapshot: PetSnapshot
    let needs: [String: Double]
    let resting: Bool
    let stale: Bool
    var emotionLabel: String? = nil
    var quietHours = false
    var care: PetCareEpisode? = nil
    var longReturn = false
    var fatigue = 0.0

    func value(_ need: PetNeed) -> Double { needs[need.rawValue, default: 0] }
    var priorities: [PetNeed] {
        // Energy is being replenished during sleep; do not ask the user to wake the dog.
        PetNeed.allCases.filter { !resting || $0 != .energy }.sorted {
            if value($0) == value($1) {
                return PetNeed.allCases.firstIndex(of: $0)! < PetNeed.allCases.firstIndex(of: $1)!
            }
            return value($0) < value($1)
        }
    }
    var urgentNeeds: [PetNeed] { priorities.filter { value($0) < 60 } }
    var criticalCare: PetNeed? {
        if !resting && (value(.energy) < 28 || fatigue >= 75) { return .energy }
        return [.fullness, .hygiene].first { value($0) <= 25 }
    }
    var wantsCompany: Bool { emotionLabel == "Stęskniona" || emotionLabel == "Smutna" }
    var companyRequest: PetNeed? {
        guard !resting, criticalCare == nil else { return nil }
        if care != nil { return nil }
        guard wantsCompany else { return nil }
        return !longReturn && value(.energy) >= 60 && fatigue < 40 && !quietHours ? .play : .contact
    }
    // The second line may only offer care that is available alongside the first.
    var secondarySuggestion: String? {
        guard !stale, !resting, care == nil, criticalCare == nil, companyRequest == nil else { return nil }
        return urgentNeeds.dropFirst().first { need in
            need != .play || (!quietHours && value(.energy) >= 35)
        }?.suggestion
    }

    var headline: String {
        if resting && snapshot.rhythmOffset != nil { return "Śpi — odezwie się po pobudce" }
        if let care, care.kind == "sick", care.stage == 0 { return "Podasz mi lek?" }
        if let criticalCare {
            return (care?.kind == "sick" ? "Lek już dostałam. " : "") + criticalCare.suggestion
        }
        if let care {
            if care.kind == "sick" { return "Lek już dostałam. Odpocznę." }
            if care.kind == "sad" { return care.stage == 1 ? "Już mi lepiej. Zostań jeszcze chwilkę." : "Posiedzisz ze mną?" }
            return ["Podasz mi wodę?", "Otulisz mnie kocykiem?", "Zostaniesz przy mnie?"][care.stage]
        }
        if longReturn && companyRequest == .contact { return "Posiedzisz ze mną?" }
        if let companyRequest { return companyRequest == .play ? "Pobawimy się razem?" : "Przytulisz mnie?" }
        if stale { return "Zajrzyj do pieska" }
        return urgentNeeds.first?.suggestion ?? "Wszystko w porządku"
    }
    var moodLabel: String {
        if let care {
            let label: String
            switch care.kind {
            case "sad": label = care.stage == 1 ? "Spokojniejsza" : (care.fromAbsence == true ? "Stęskniona" : "Smutna")
            case "sick": label = care.stage == 1 ? "Zdrowieję" : "Chora"
            default: label = "Osłabiona"
            }
            return resting ? "Śpi · " + label.lowercased() : label
        }
        if resting {
            guard let emotionLabel else { return "Odpoczywa" }
            return wantsCompany || emotionLabel == "Markotna" ? "Śpi · " + emotionLabel.lowercased() : "Śpi spokojnie"
        }
        return emotionLabel ?? PetSnapshot.moods[snapshot.mood, default: "Spokojny dzień"]
    }
}

// BEGIN GENERATED EMOTION RULES
private enum EmotionRules {
    static let joyLimit = 20.0
    static let joyHalfLife = 1200.0
    static let contentAfter = 1800.0
    static let longingAfter = 3600.0
    static let sadAfter = 7200.0
    static let longingLimit = 18000.0
    static let settlingSeconds = 60.0
    static let weights: [String: Double] = ["contact": 0.3, "play": 0.25, "fullness": 0.2, "energy": 0.15, "hygiene": 0.1]
}
// END GENERATED EMOTION RULES
