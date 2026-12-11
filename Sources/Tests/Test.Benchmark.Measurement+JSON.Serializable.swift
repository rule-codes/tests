public import JSON
import Time

extension Test.Benchmark.Measurement: JSON.Serializable {
    public static func serialize(_ value: Self) -> JSON {
        let durations: [JSON] = value.durations.map { JSON.number($0.in.seconds) }
        return .object([
            ("durations_seconds", .array(durations))
        ])
    }

    public static func deserialize(_ json: JSON) throws(JSON.Error) -> Self {
        guard let array = json.durations_seconds.array else {
            throw .missingKey("durations_seconds")
        }

        var durations: [Swift.Duration] = []
        durations.reserveCapacity(array.count)

        for element in array {
            let seconds: Double
            do throws(JSON.Error) {
                seconds = try Double(json: element)
            } catch {
                throw .typeMismatch(expected: "number", got: "\(element)")
            }
            durations.append(.seconds(seconds))
        }

        return Self(durations: durations)
    }
}
