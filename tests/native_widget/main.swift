import Foundation

var checks = 0
func check(_ condition: Bool, _ message: String) {
    checks += 1
    if !condition { fatalError(message) }
}

let fixtureURL = URL(fileURLWithPath: CommandLine.arguments[1])
let fixtures = try JSONSerialization.jsonObject(with: Data(contentsOf: fixtureURL)) as! [[String: Any]]
for (index, fixture) in fixtures.enumerated() {
    let data = try JSONSerialization.data(withJSONObject: fixture["save"]!)
    guard let snapshot = PetSnapshot.fromGameSave(data) else { fatalError("Fixture \(index) rejected") }
    let at = fixture["at"] as! Double
    var fixtureCalendar = Calendar.current
    if fixture["utc"] as? Bool == true { fixtureCalendar.timeZone = TimeZone(secondsFromGMT: 0)! }
    let status = snapshot.projected(at: Date(timeIntervalSince1970: at), calendar: fixtureCalendar)
    if let emotion = fixture["emotion"] as? String { check(status.emotionLabel == emotion, "Emotion parity \(index)") }
    if let display = fixture["display"] as? String { check(status.moodLabel == display, "Visible mood parity \(index)") }
    if let condition = fixture["condition"] as? String { check((status.care?.kind ?? "") == condition, "Care parity \(index)") }
    let expected = fixture["needs"] as! [String: Double]
    for need in PetNeed.allCases {
        check(abs(status.value(need) - expected[need.rawValue]!) < 0.00001, "Godot parity fixture \(index): \(need)")
    }
    check(status.resting == fixture["resting"] as! Bool, "Wake threshold parity \(index)")
}

let sampleSave = fixtures[0]["save"] as! [String: Any]
for (kind, label) in [("sad", "Smutna"), ("weak", "Osłabiona")] {
    var file = sampleSave
    var dog = file["pet"] as! [String: Any]
    let seen = dog["last_seen_at"] as! Double
    dog["care_episode"] = ["kind": kind, "stage": 0, "until": seen + 600]
    dog["resting"] = false
    file["pet"] = dog
    let s = PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: file))!
    let status = s.projected(at: Date(timeIntervalSince1970: seen))
    check(status.moodLabel.lowercased().contains(label.lowercased()) && status.companyRequest == nil, "Care episode is visible")
    check(s.projected(at: Date(timeIntervalSince1970: seen + 600)).care == nil, "Expired care episode")
    if kind == "sad" {
        dog["care_episode"] = ["kind": kind, "stage": 1, "until": seen + 600]
        file["pet"] = dog
        let calmer = PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: file))!
        check(calmer.projected(at: Date(timeIntervalSince1970: seen)).moodLabel.lowercased().contains("spokojniejsza"), "Paw stage matches game")
    }
}
var sickFile = sampleSave
var sickDog = sickFile["pet"] as! [String: Any]
let sickSeen = sickDog["last_seen_at"] as! Double
sickDog["resting"] = false
func sickSnapshot(stage: Int, until: Double) throws -> PetSnapshot? {
    sickDog["care_episode"] = ["kind": "sick", "stage": stage, "until": until]
    sickFile["pet"] = sickDog
    return PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: sickFile))
}
var returningDog = try sickSnapshot(stage: 0, until: 0)!
let returnDate = Date(timeIntervalSince1970: sickSeen)
returningDog.careEpisode = PetCareEpisode(kind: "sad", until: sickSeen + 900, stage: 0, fromAbsence: true)
check(returningDog.projected(at: returnDate).care == nil, "Ignore a forced old absence episode")
returningDog.careEpisode?.helping = true
check(returningDog.projected(at: returnDate).moodLabel == "Stęskniona", "Keep a voluntary visit")
var needsCare = PetSnapshot(version: 1, petID: "care", name: "Gloria", savedAt: sickSeen,
    needs: ["fullness": 18, "energy": 90, "hygiene": 80, "play": 86, "contact": 80], resting: false, sociability: 0.5, mood: "calm")
needsCare.careEpisode = PetCareEpisode(kind: "sad", until: sickSeen + 900, stage: 0)
check(needsCare.projected(at: returnDate).headline == PetNeed.fullness.suggestion, "Food before gentle company")
needsCare.careEpisode = PetCareEpisode(kind: "sick", until: 0, stage: 0)
check(needsCare.projected(at: returnDate).headline == "Podasz mi lek?", "Dose before food")
needsCare.careEpisode = PetCareEpisode(kind: "sick", until: sickSeen + 60, stage: 1)
check(needsCare.projected(at: returnDate).headline.hasSuffix(PetNeed.fullness.suggestion), "Food once treated")
needsCare.fatigue = 82
check(needsCare.projected(at: returnDate).criticalCare == .energy, "Exhaustion has priority once treated")
let untreated = try sickSnapshot(stage: 0, until: 0)!
let farAhead = untreated.projected(at: Date(timeIntervalSince1970: sickSeen + 14 * 86400))
check(farAhead.moodLabel == "Chora" && farAhead.headline == "Podasz mi lek?" && farAhead.companyRequest == nil, "Only medicine ends untreated illness")
let treated = try sickSnapshot(stage: 1, until: sickSeen + 60)!
check(treated.projected(at: Date(timeIntervalSince1970: sickSeen + 20)).moodLabel == "Zdrowieję", "Mood reflects recovery after the dose")
check(treated.widgetTimelineDates(from: Date(timeIntervalSince1970: sickSeen))[1] == Date(timeIntervalSince1970: sickSeen + 60), "Widget refresh includes the end of recovery between quarter-hour entries")
check(treated.projected(at: Date(timeIntervalSince1970: sickSeen + 59)).headline.contains("Lek już dostałam"), "Show rest after the dose")
check(treated.projected(at: Date(timeIntervalSince1970: sickSeen + 60)).care == nil, "Automatic recovery deadline matches the game")
let invalidMedicine = try sickSnapshot(stage: 1, until: 0)
check(invalidMedicine == nil, "Reject a dose without a recovery deadline")
var legacySave = sampleSave
legacySave["schema_version"] = 4
check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: legacySave)) != nil, "Keep reading v4 alongside v5")
var malformed = sampleSave
malformed["schema_version"] = 99
check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: malformed)) != nil, "Accept future schema with valid widget fields")
for version: Any in [0, 3, -1, 4.5, "15", NSNull()] {
    malformed["schema_version"] = version
    check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: malformed)) == nil, "Reject unsupported or invalid schema \(version)")
}
for version in [4, 15, 16, 99, 10000] {
    malformed = sampleSave
    malformed["schema_version"] = version
    malformed["new_game_system"] = ["anything": true]
    check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: malformed)) != nil, "Ignore additive fields in v\(version)")
    var invalidPet = sampleSave["pet"] as! [String: Any]
    invalidPet["needs"] = ["energy": 20]
    malformed["pet"] = invalidPet
    check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: malformed)) == nil, "Still validate required fields in v\(version)")
}
for invalid: Any in [-1, 101, "hungry", NSNull()] {
    malformed = sampleSave
    malformed["schema_version"] = 99
    var invalidPet = sampleSave["pet"] as! [String: Any]
    var needs = invalidPet["needs"] as! [String: Any]
    needs["energy"] = invalid
    invalidPet["needs"] = needs
    malformed["pet"] = invalidPet
    check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: malformed)) == nil, "Reject invalid future need \(invalid)")
}
var brokenPet = sampleSave["pet"] as! [String: Any]
brokenPet["needs"] = ["energy": 20]
malformed = sampleSave
malformed["pet"] = brokenPet
check(PetSnapshot.fromGameSave(try JSONSerialization.data(withJSONObject: malformed)) == nil, "Reject missing needs")
check(PetSnapshot.fromGameSave(Data("{partial".utf8)) == nil, "Reject partial write")

let example = PetSnapshot.example
let healthy = PetSnapshot(version: 1, petID: "healthy", name: "Piesek", savedAt: 0,
                          needs: Dictionary(uniqueKeysWithValues: PetNeed.allCases.map { ($0.rawValue, 90.0) }),
                          resting: false, sociability: 0.5, mood: "calm")
check(healthy.projected(at: Date(timeIntervalSince1970: 0)).urgentNeeds.isEmpty, "Healthy pet has no invented urgency")
check(example.projected(at: Date(timeIntervalSince1970: 0)).priorities.first == .fullness, "Lowest need comes first")
check(example.projected(at: Date(timeIntervalSince1970: 8 * 3600)).stale, "Stale state requires opening the game")
check(!example.projected(at: Date(timeIntervalSince1970: -100)).stale, "Clock rollback is not stale")
let sleeping = PetSnapshot(version: 1, petID: "sleep", name: "Śpioch", savedAt: 0,
                           needs: ["fullness": 20, "energy": 15, "hygiene": 70, "play": 20, "contact": 80],
                           resting: true, sociability: 1, mood: "sleepy").projected(at: Date(timeIntervalSince1970: 1))
check(!sleeping.priorities.contains(.energy), "No request to wake a sleeping pet")
check(sleeping.priorities.first == .fullness, "Tied needs have deterministic priority")

let temp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: temp, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: temp) }
let shared = temp.appendingPathComponent(PetWidgetConfig.filename)
check(PetSnapshot.read(from: shared) == nil, "First launch without a snapshot")
try JSONEncoder().encode(example).write(to: shared, options: .atomic)
check(PetSnapshot.read(from: shared) == example, "Shared snapshot round trip")
try Data("{broken".utf8).write(to: shared)
check(PetSnapshot.read(from: shared) == nil, "Malformed shared snapshot is safe")
try Data(repeating: 32, count: 20_000).write(to: shared)
check(PetSnapshot.read(from: shared) == nil, "Oversized shared snapshot is safe")
var pair = PetSnapshot(version: 1, petID: "test", name: "Luna", savedAt: 12 * 3600,
                       needs: ["fullness": 30, "play": 39, "energy": 90, "hygiene": 85, "contact": 64],
                       resting: false, sociability: 0.5, mood: "calm", rhythmOffset: 0)
var utcPair = Calendar(identifier: .gregorian)
utcPair.timeZone = TimeZone(secondsFromGMT: 0)!
func lines(_ minutes: Double) -> PetStatus {
    pair.projected(at: Date(timeIntervalSince1970: pair.savedAt + minutes * 60), calendar: utcPair)
}
check(lines(0).secondarySuggestion == PetNeed.play.suggestion, "Healthy active dog can have two compatible needs")
check(lines(80).resting && lines(80).secondarySuggestion == nil, "No extra request when asleep")
check(!lines(540).stale && lines(540).value(.hygiene) < lines(480).value(.hygiene), "Scheduled needs continue after eight hours")
check(lines(4320).stale && lines(4320).secondarySuggestion == nil, "Bounded three-day forecast")
for condition in ["sad", "weak", "sick"] {
    for step in [0, 1] {
        pair.careEpisode = PetCareEpisode(kind: condition, until: condition == "sick" && step == 0 ? 0 : pair.savedAt + 60, stage: step)
        check(lines(0).care != nil && lines(0).secondarySuggestion == nil, "No play during care")
    }
}
let noon = Double(100 * 86400 + 12 * 3600 + 823)
let full = Dictionary(uniqueKeysWithValues: PetNeed.allCases.map { ($0.rawValue, 96.0) })
var unattended = PetSnapshot(version: 1, petID: "return", name: "Gloria", savedAt: noon, needs: full,
    resting: false, sociability: 0.5, mood: "calm", rhythmOffset: 0,
    emotion: PetEmotion(parts: full, joy: 0, lonely: 0, awake: 0, at: noon, zone: 0, offset: 0, pause_until: noon))
let start = Date(timeIntervalSince1970: noon)
let timeline = unattended.widgetTimelineDates(from: start, calendar: utcPair)
check(timeline == Set(timeline).sorted() && timeline.first == start && timeline.last == start.addingTimeInterval(72 * 3600), "Unique chronological timeline to three days")
for (hours, condition, portrait) in [(9, "sad", "puppy-sit_idle"), (24, "weak", "puppy-sit_idle"), (48, "sick", "puppy-idle_lie")] {
    let edge = start.addingTimeInterval(Double(hours) * 3600)
    let before = unattended.projected(at: edge.addingTimeInterval(-1), calendar: utcPair)
    let status = unattended.projected(at: edge, calendar: utcPair)
    check(timeline.contains(edge) && before.care?.kind != condition && status.care?.kind == condition, "Exact transition \(condition)")
    check(status.portraitName == portrait && status.secondarySuggestion == nil, "Matching portrait and no play during \(condition)")
    if hours == 24 { check(status.headline == PetNeed.fullness.suggestion && status.featuredNeed == .fullness, "Feed first") }
    if hours == 48 { check(status.headline.contains("lek") && status.moodLabel == "Chora", "Medicine before hunger") }
}
let sleepingIll = unattended.projected(at: start.addingTimeInterval(49 * 3600), calendar: utcPair)
check(sleepingIll.resting && sleepingIll.headline.contains("Po pobudce") && sleepingIll.portraitName == "puppy-sleep", "Wait for waking while ill")
check(unattended.careEpisode == nil && unattended.needs == full, "Forecast leaves saved snapshot untouched")
unattended.emotion?.care_gap = 43201
check(!unattended.isValid, "Reject overflowing care gap")
unattended.emotion?.care_gap = 0
unattended.careEpisode = PetCareEpisode(kind: "weak", until: noon + 1, stage: 0, prolonged: true)
check(!unattended.isValid, "Persistent weakness cannot carry an expiry")
print("Widget: \(checks) checks passed; \(fixtures.count) projections match Godot")
