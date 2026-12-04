public import Cardinal
import Formatter
import Time

extension Tests {
    /// Performance benchmark suite for running and reporting multiple benchmarks.
    public struct Suite {
        /// Name of the performance suite for reporting.
        public let name: Swift.String
        private var benchmarks: [(name: Swift.String, measurement: Test.Benchmark.Measurement)] = []

        /// Creates a new performance suite with the given name.
        public init(name: Swift.String) {
            self.name = name
        }
    }
}

extension Tests.Suite {
    /// Run and measure a synchronous benchmark operation.
    public mutating func benchmark<T>(
        _ name: Swift.String,
        warmup: Cardinal = 0,
        iterations: Cardinal = 10,
        operation: () -> T
    ) -> T {
        let (result, measurement) = Tests.measure(
            warmup: warmup,
            iterations: iterations,
            operation: operation
        )
        benchmarks.append((name, measurement))
        return result
    }

    /// Run and measure an asynchronous benchmark operation.
    public mutating func benchmark<T, E: Swift.Error>(
        _ name: Swift.String,
        warmup: Cardinal = 0,
        iterations: Cardinal = 10,
        operation: () async throws(E) -> T
    ) async throws(E) -> T {
        let (result, measurement) = try await Tests.measure(
            warmup: warmup,
            iterations: iterations,
            operation: operation
        )
        benchmarks.append((name, measurement))
        return result
    }

    /// Print a formatted report of all benchmarks in the suite.
    public func report(metric: Test.Benchmark.Metric = .median) {
        let boxWidth = 58
        let centeredTitle = Tests.center(name, width: boxWidth)

        print("\n╔══════════════════════════════════════════════════════════╗")
        print("║\(centeredTitle)║")
        print("╚══════════════════════════════════════════════════════════╝\n")

        let maxNameLength = benchmarks.map { $0.name.count }.max() ?? 0

        for (name, measurement) in benchmarks {
            let value = metric.extract(from: measurement)
            let paddedName = pad(name, to: maxNameLength)
            print(
                "  \(paddedName)  \(value.formatted(Formatter::Formatter.Duration(numeric: Formatter::Formatter.Number())))"
            )
        }

        print("\n╚══════════════════════════════════════════════════════════╝\n")
    }

    private func pad(_ string: Swift.String, to length: Int) -> Swift.String {
        if string.count >= length { return string }
        return string + Swift.String(repeating: " ", count: length - string.count)
    }
}

extension Tests.Suite {
    @available(*, deprecated, message: "warmup: and iterations: are Cardinal")
    @_disfavoredOverload
    public mutating func benchmark<T, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        _ name: Swift.String,
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        operation: () -> T
    ) -> T {
        benchmark(
            name,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            operation: operation
        )
    }

    @available(*, deprecated, message: "warmup: and iterations: are Cardinal")
    @_disfavoredOverload
    public mutating func benchmark<T, E: Swift.Error, Warmup: BinaryInteger, Iterations: BinaryInteger>(
        _ name: Swift.String,
        warmup: Warmup? = Int?.none,
        iterations: Iterations? = Int?.none,
        operation: () async throws(E) -> T
    ) async throws(E) -> T {
        try await benchmark(
            name,
            warmup: warmup.map { Cardinal(UInt(clamping: $0)) } ?? 0,
            iterations: iterations.map { Cardinal(UInt(clamping: $0)) } ?? 10,
            operation: operation
        )
    }
}
