//
//  DependencyContainer.swift
//  Modules
//
//  Created by Stephane Magne on 2025-11-24.
//

import Foundation

// MARK: - Thread-Safe Lock Wrapper

/// A simple lock wrapper for thread-safe access to a value
final class Locked<Value>: @unchecked Sendable {
    private var value: Value
    private let lock = NSLock()
    
    init(_ value: Value) {
        self.value = value
    }
    
    func withLock<Result>(_ body: (inout Value) throws -> Result) rethrows -> Result {
        lock.lock()
        defer { lock.unlock() }
        return try body(&value)
    }

    func copy() -> Locked<Value> {
        return Locked(value)
    }
}

// MARK: - Dependency Error

public enum DependencyError: Error, CustomStringConvertible {
    case missingDependencies([String])
    case missingInputs([String])
    case resolutionFailed(String)
    case registrationExists(String)
    case inputNotFound(String)
    
    public var description: String {
        switch self {
        case .missingDependencies(let types):
            "Missing dependencies: \(types.joined(separator: ", "))"
        case .missingInputs(let types):
            "Missing inputs: \(types.joined(separator: ", "))"
        case .resolutionFailed(let message):
            message
        case .registrationExists(let message):
            message
        case .inputNotFound(let type):
            "Input not found: \(type)"
        }
    }
}

// MARK: - Requirement

/// A type-erased requirement for module dependency validation
public struct Requirement {
    fileprivate let key: RegistrationKey
    fileprivate let description: String
    fileprivate let isOptional: Bool
    fileprivate let accessorName: String?

    /// Requires a type-only dependency
    public init<T>(_ type: T.Type, as accessorName: String? = nil) {
        self.key = RegistrationKey(type: type)
        self.description = String(describing: type)
        self.isOptional = false
        self.accessorName = accessorName
    }
    
    /// Requires a keyed dependency
    public init<T, Key: Hashable>(_ type: T.Type, key: Key, as accessorName: String? = nil) {
        self.key = RegistrationKey(type: type, key: key)
        self.description = "\(String(describing: type)) [key: \(String(describing: Key.self)).\(key)]"
        self.isOptional = false
        self.accessorName = accessorName
    }
    
    /// Requires an optional type-only dependency
    public init<T>(optional type: T.Type, as accessorName: String? = nil) {
        self.key = RegistrationKey(type: type)
        self.description = String(describing: type)
        self.isOptional = true
        self.accessorName = accessorName
    }
    
    /// Requires an optional keyed dependency
    public init<T, Key: Hashable>(optional type: T.Type, key: Key, as accessorName: String? = nil) {
        self.key = RegistrationKey(type: type, key: key)
        self.description = "\(String(describing: type)) [key: \(String(describing: Key.self)).\(key)]"
        self.isOptional = true
        self.accessorName = accessorName
    }
}

// MARK: - Requirements Builder

/// Result builder for declaring module requirements
@resultBuilder
public struct RequirementsBuilder {
    public static func buildBlock(_ components: Requirement...) -> [Requirement] {
        components
    }
}

// MARK: - Input Requirement

/// A type-erased input requirement for module configuration validation.
/// Inputs are runtime configuration values provided by the caller before building a child module.
/// Unlike dependencies, inputs are NOT copied to grandchildren - they exist only for the immediate child.
public struct InputRequirement {
    fileprivate let typeId: ObjectIdentifier
    fileprivate let description: String
    
    /// Requires an input of the specified type
    public init<T>(_ type: T.Type) {
        self.typeId = ObjectIdentifier(type)
        self.description = String(describing: type)
    }
}

// MARK: - Input Store

/// Thread-safe storage for input values.
/// Inputs are runtime configuration values that are provided before building a child module.
/// The InputStore is shared by reference (not copied) so parent-provided inputs flow to children.
public final class InputStore: @unchecked Sendable {
    private var store: [ObjectIdentifier: Any] = [:]
    private let lock = NSLock()
    
    public init() {}
    
    /// Provides an input value of the specified type
    public func provide<T>(_ input: T) {
        let key = ObjectIdentifier(T.self)
        lock.lock()
        defer { lock.unlock() }
        store[key] = input
    }
    
    /// Resolves an input value of the specified type
    public func resolve<T>(_ type: T.Type) throws -> T {
        let key = ObjectIdentifier(T.self)
        lock.lock()
        defer { lock.unlock() }
        guard let value = store[key] as? T else {
            throw DependencyError.inputNotFound(String(describing: type))
        }
        return value
    }
    
    /// Checks if an input of the specified type exists
    func canResolve(_ typeId: ObjectIdentifier) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return store[typeId] != nil
    }
    
    /// Returns all registered input type descriptions for diagnostics
    func registeredInputDescriptions() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return store.keys.map { "\($0)" }
    }
}

// MARK: - Registration Key

/// Composite key for dependency registration supporting both type-only and keyed registration
struct RegistrationKey: Hashable {
    let typeId: ObjectIdentifier
    let keyTypeId: ObjectIdentifier?
    let keyHashValue: Int?
    
    /// Whether this is a keyed registration
    var isKeyed: Bool {
        keyTypeId != nil
    }
    
    /// Type-only key
    init(type: Any.Type) {
        self.typeId = ObjectIdentifier(type)
        self.keyTypeId = nil
        self.keyHashValue = nil
    }
    
    /// Type + key
    init<T, Key: Hashable>(type: T.Type, key: Key) {
        self.typeId = ObjectIdentifier(type)
        self.keyTypeId = ObjectIdentifier(Key.self)
        self.keyHashValue = key.hashValue
    }
    
    /// ObjectIdentifier-based key (for internal lookup)
    init(typeId: ObjectIdentifier) {
        self.typeId = typeId
        self.keyTypeId = nil
        self.keyHashValue = nil
    }
}

// MARK: - Registration Metadata

private enum RegistrationScope: String {
    case transient
    case singleton
    case scoped
}

/// Stores additional information about a registration for debugging
private struct RegistrationMetadata {
    let typeDescription: String
    var scope: RegistrationScope
    let file: String
    let line: Int
    let keyDescription: String?
}

// MARK: - Type-Erased Container (Internal)

/// Internal type-erased wrapper for parent chain traversal
final class AnyDependencyContainer: @unchecked Sendable {
    private let _resolve: @Sendable (RegistrationKey) -> Any?
    private let _canResolve: @Sendable (RegistrationKey) -> Bool
    private let _findKeyedRegistrations: @Sendable (ObjectIdentifier) -> [String]
    private let _hasNonKeyedRegistration: @Sendable (ObjectIdentifier) -> Bool
    private let _diagnose: @Sendable (Int) -> String
    
    init<Marker>(_ container: DependencyContainer<Marker>) {
        self._resolve = { key in
            container.resolveErased(key: key)
        }
        self._canResolve = { key in
            container.canResolveErased(key: key)
        }
        self._findKeyedRegistrations = { typeId in
            container.findKeyedRegistrations(for: typeId)
        }
        self._hasNonKeyedRegistration = { typeId in
            container.hasNonKeyedRegistration(for: typeId)
        }
        self._diagnose = { level in
            container.diagnose(level: level)
        }
    }
    
    fileprivate func resolve(_ key: RegistrationKey) -> Any? {
        _resolve(key)
    }
    
    fileprivate func canResolve(_ key: RegistrationKey) -> Bool {
        _canResolve(key)
    }
    
    fileprivate func findKeyedRegistrations(for typeId: ObjectIdentifier) -> [String] {
        _findKeyedRegistrations(typeId)
    }
    
    fileprivate func hasNonKeyedRegistration(for typeId: ObjectIdentifier) -> Bool {
        _hasNonKeyedRegistration(typeId)
    }
    
    fileprivate func diagnose(level: Int) -> String {
        return _diagnose(level)
    }
}


// MARK: - Dependency Container

/// A typed dependency container.
///
/// The `Marker` type parameter provides compile-time safety by ensuring
/// containers are only used by their intended modules. The only way to
/// create a `DependencyContainer<MyModule>` is through `MyModule.register(in:)`.
///
/// ## Usage
/// ```swift
/// // Root container
/// let root = DependencyContainer<AppRoot>()
///
/// // Module registration returns typed container
/// let paymentContainer = PaymentModule.register(in: root)
///
/// // Coordinators require the correct container type
/// let coordinator = PaymentCoordinator(container: paymentContainer)
/// ```
///
/// ## Keyed Dependencies
/// When you need multiple instances of the same type, use a simple enum as a key:
/// ```swift
/// // Define in your client module (no DI imports needed)
/// enum AnalyticsClientKey {
///     case amplitude
///     case statsig
/// }
///
/// // Registration
/// try container.registerSingleton(AnalyticsClient.self, key: AnalyticsClientKey.amplitude) { ... }
/// try container.registerSingleton(AnalyticsClient.self, key: AnalyticsClientKey.statsig) { ... }
///
/// // Resolution
/// let amplitude = try container.resolve(AnalyticsClient.self, key: AnalyticsClientKey.amplitude)
/// ```
///
/// ## Inputs (Runtime Configuration)
/// Use inputs for runtime configuration values that need to be provided before building a child:
/// ```swift
/// // Parent provides input before building child
/// container.provideInput(LoggerConfiguration(domain: "FeatureA"))
/// let child = container.buildChild(FeatureA.Dependencies.self)
///
/// // Child resolves input in its registration
/// let config = try container.resolveInput(LoggerConfiguration.self)
/// ```
public final class DependencyContainer<Marker>: @unchecked Sendable {
    
    private let factories: Locked<[RegistrationKey: @Sendable (DependencyContainer<Marker>) -> Any]>
    private let scopedFactories: Locked<[RegistrationKey: @Sendable (DependencyContainer<Marker>) -> Any]>
    private let scopedCache: Locked<[RegistrationKey: Any]>
    private let metadata: Locked<[RegistrationKey: RegistrationMetadata]>
    private let parent: AnyDependencyContainer?
    
    /// Storage for input values. Shared by reference across parent/child containers.
    private let inputStore: InputStore
    
    // MARK: - Initialization
    
    /// Creates a root container. Only use this for the app root.
    public init() where Marker == AppRoot {
        self.factories = Locked([:])
        self.scopedFactories = Locked([:])
        self.scopedCache = Locked([:])
        self.metadata = Locked([:])
        self.parent = nil
        self.inputStore = InputStore()
    }
    
    /// Internal initializer for creating child containers.
    private init(
        parent: AnyDependencyContainer,
        metadata: Locked<[RegistrationKey: RegistrationMetadata]>,
        inputStore: InputStore
    ) {
        self.parent = parent
        self.factories = Locked([:])
        self.scopedFactories = Locked([:])
        self.scopedCache = Locked([:]) // Each child gets a fresh scope cache
        self.metadata = metadata
        self.inputStore = inputStore // Shared by reference - inputs flow to children
    }
    
    // MARK: - Building Child Containers
    
    private func build<T: DependencyRequirements>(
        _ dependencyType: T.Type
    ) -> (child: T, childContainer: DependencyContainer<T>) {
        let moduleContainer: DependencyContainer<T> = copy()
        
        let dependencies = dependencyType.init(moduleContainer)
        
        // Register any local/downstream dependencies here
        dependencies.registerDependencies(in: moduleContainer)
        
        // Validate input requirements (inputs must be provided before building)
        moduleContainer.validateInputRequirements(dependencies.inputRequirements)
        
        // Validate dependency requirements
        moduleContainer.validateRequirements(dependencies.requirements)
        
        return (dependencies, moduleContainer)
    }
    
    public func buildChild<T: DependencyRequirements>(_ dependencyType: T.Type) -> T {
        return build(dependencyType).child
    }
    
    public func buildChildContainer<T: DependencyRequirements>(_ dependencyType: T.Type) -> DependencyContainer<T> {
        return build(dependencyType).childContainer
    }
    
    // MARK: - Input Management
    
    /// Provides an input value that will be available to this container and all child containers.
    ///
    /// Inputs are runtime configuration values provided by the caller before building a child module.
    /// Unlike dependencies, inputs are meant for configuration data that doesn't belong in the dependency graph.
    ///
    /// The explicit type parameter enables static analysis tools to verify that all required inputs
    /// are provided before building child modules.
    ///
    /// ## Example
    /// ```swift
    /// // Before building a child that needs configuration:
    /// container.provideInput(LoggerConfiguration.self, LoggerConfiguration(domain: "FeatureA"))
    /// let child = container.buildChild(FeatureA.Dependencies.self)
    /// ```
    ///
    /// - Parameters:
    ///   - type: The type of the input (used for static analysis verification)
    ///   - input: The input value to provide
    public func provideInput<T>(_ type: T.Type, _ input: T) {
        inputStore.provide(input)
    }
    
    /// Resolves an input value of the specified type.
    ///
    /// Use this within factory closures to access configuration that was provided via `provideInput()`.
    ///
    /// ## Example
    /// ```swift
    /// try container.registerInstance(Logger.self) {
    ///     let config = try container.resolveInput(LoggerConfiguration.self)
    ///     return Logger(configuration: config)
    /// }
    /// ```
    ///
    /// - Parameter type: The type of input to resolve
    /// - Returns: The input value
    /// - Throws: `DependencyError.inputNotFound` if no input of the specified type exists
    public func resolveInput<T>(_ type: T.Type) throws -> T {
        try inputStore.resolve(type)
    }
    
    /// Validates that all required inputs are available.
    ///
    /// - Parameter inputRequirements: Array of input requirements to validate
    private func validateInputRequirements(_ inputRequirements: [InputRequirement]) {
        let missing = inputRequirements.filter { req in
            !inputStore.canResolve(req.typeId)
        }
        
        if !missing.isEmpty {
            let descriptions = missing.map { $0.description }
            let missingList = descriptions.joined(separator: ", ")
            fatalError("""
                Missing inputs: \(missingList)
                
                Ensure provideInput(Type.self, value) is called BEFORE buildChild().
                If you have a provideInput call, check that it executes before this buildChild call.
                """)
        }
    }
    
    // MARK: - Registration (Type-Only)
    
    /// Registers a transient dependency (new instance each resolve).
    ///
    /// - Parameters:
    ///   - type: The type to register
    ///   - override: If true, allows replacing an existing registration.
    ///   - factory: Closure that creates the instance, receiving the container for resolving other dependencies (can throw)
    public func registerInstance<T>(
        _ type: T.Type,
        override: Bool = false,
        file: String = #file,
        line: Int = #line,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let key = RegistrationKey(type: type)
        try register(key: key, type: type, in: factories, scope: .transient, keyDescription: nil, override: override, file: file, line: line, factory: factory)
    }
    
    /// Registers a singleton dependency (one instance, lazily created).
    ///
    /// The instance is created on first resolve and cached for subsequent calls.
    /// All child containers share the same instance.
    ///
    /// - Parameters:
    ///   - type: The type to register
    ///   - override: If true, allows replacing an existing registration.
    ///   - factory: Closure that creates the instance, receiving the container for resolving other dependencies (called once on first resolve, can throw)
    public func registerSingleton<T>(
        _ type: T.Type,
        override: Bool = false,
        file: String = #file,
        line: Int = #line,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let cache = Locked<T?>(nil)
        
        try registerInstance(type, override: override, file: file, line: line) { container in
            if let cached = cache.withLock({ $0 }) {
                return cached
            }
            let instance = try factory(container)
            cache.withLock { $0 = instance }
            return instance
        }
        
        // Update metadata to reflect singleton scope
        let key = RegistrationKey(type: type)
        metadata.withLock {
            $0[key]?.scope = .singleton
        }
    }
    
    // MARK: - Registration (Keyed)
    
    /// Registers a transient dependency with a key for disambiguation.
    ///
    /// Use this when you need multiple instances of the same type.
    ///
    /// - Parameters:
    ///   - type: The type to register
    ///   - key: A hashable key for disambiguation (typically an enum case)
    ///   - override: If true, allows replacing an existing registration.
    ///   - factory: Closure that creates the instance, receiving the container for resolving other dependencies (can throw)
    public func registerInstance<T, Key: Hashable>(
        _ type: T.Type,
        key: Key,
        override: Bool = false,
        file: String = #file,
        line: Int = #line,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let registrationKey = RegistrationKey(type: type, key: key)
        let keyDescription = "\(String(describing: Key.self)).\(key)"
        try register(key: registrationKey, type: type, in: factories, scope: .transient, keyDescription: keyDescription, override: override, file: file, line: line, factory: factory)
    }
    
    /// Registers a singleton dependency with a key for disambiguation.
    ///
    /// Use this when you need multiple instances of the same type.
    /// The instance is created on first resolve and cached for subsequent calls.
    ///
    /// - Parameters:
    ///   - type: The type to register
    ///   - key: A hashable key for disambiguation (typically an enum case)
    ///   - override: If true, allows replacing an existing registration.
    ///   - factory: Closure that creates the instance, receiving the container for resolving other dependencies (called once on first resolve, can throw)
    public func registerSingleton<T, Key: Hashable>(
        _ type: T.Type,
        key: Key,
        override: Bool = false,
        file: String = #file,
        line: Int = #line,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let cache = Locked<T?>(nil)
        
        try registerInstance(type, key: key, override: override, file: file, line: line) { container in
            if let cached = cache.withLock({ $0 }) {
                return cached
            }
            let instance = try factory(container)
            cache.withLock { $0 = instance }
            return instance
        }
        
        // Update metadata to reflect singleton scope
        let registrationKey = RegistrationKey(type: type, key: key)
        metadata.withLock {
            $0[registrationKey]?.scope = .singleton
        }
    }
    
    // MARK: - Registration (Scoped)
    
    /// Registers a scoped dependency. A new instance is created once per scope (i.e., per module container).
    public func registerScoped<T>(
        _ type: T.Type,
        override: Bool = false,
        file: String = #file,
        line: Int = #line,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let key = RegistrationKey(type: type)
        try register(key: key, type: type, in: scopedFactories, scope: .scoped, keyDescription: nil, override: override, file: file, line: line, factory: factory)
    }
    
    /// Registers a scoped dependency with a key. A new instance is created once per scope.
    public func registerScoped<T, Key: Hashable>(
        _ type: T.Type,
        key: Key,
        override: Bool = false,
        file: String = #file,
        line: Int = #line,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let registrationKey = RegistrationKey(type: type, key: key)
        let keyDescription = "\(String(describing: Key.self)).\(key)"
        try register(key: registrationKey, type: type, in: scopedFactories, scope: .scoped, keyDescription: keyDescription, override: override, file: file, line: line, factory: factory)
    }
    
    // MARK: - Registration (Internal)
    
    private func register<T>(
        key: RegistrationKey,
        type: T.Type,
        in registry: Locked<[RegistrationKey: @Sendable (DependencyContainer<Marker>) -> Any]>,
        scope: RegistrationScope,
        keyDescription: String?,
        override: Bool,
        file: String,
        line: Int,
        factory: @escaping @Sendable (DependencyContainer<Marker>) throws -> T
    ) throws {
        let existsLocally = registry.withLock { $0[key] != nil }
        
        if existsLocally, !override {
            let keyDesc = keyDescription ?? "type-only"
            throw DependencyError.registrationExists("Dependency \(type) with key \(keyDesc) already registered. Use override: true to replace.")
        }
        
        let existsInParent = !existsLocally && (parent?.canResolve(key) ?? false)
        
        if existsInParent, !override {
            #if DEBUG
            let keyDesc = keyDescription ?? "type-only"
            assertionFailure("""
            ⚠️ Dependency Shadowing Detected ⚠️
            Type: \(type) (key: \(keyDesc))
            Location: Child container (this registration)
            Parent: Already provides this dependency.
            Action: To use the parent's version, remove this registration. To replace it, set override: true.
            """)
            #endif
        }
        
        // Wrap the throwing factory to convert errors to fatalError at resolution time
        let wrappedFactory: @Sendable (DependencyContainer<Marker>) -> Any = { container in
            do {
                return try factory(container)
            } catch {
                fatalError("Failed to resolve \(type): \(error)")
            }
        }
        
        registry.withLock { $0[key] = wrappedFactory }
        metadata.withLock {
            $0[key] = RegistrationMetadata(
                typeDescription: String(describing: T.self),
                scope: scope,
                file: file,
                line: line,
                keyDescription: keyDescription
            )
        }
    }
    
    // MARK: - Requirement Validation
    
    /// Validates that required dependencies are available before module registration.
    private func validateRequirements(_ requirements: [Requirement]) {
        let missing = requirements.filter { req in
            !req.isOptional && !canResolveErased(key: req.key)
        }
        
        if !missing.isEmpty {
            let descriptions = missing.map { buildMissingDependencyMessage(for: $0) }
            fatalError(DependencyError.missingDependencies(descriptions).description)
        }
    }
    
    private func buildMissingDependencyMessage(for requirement: Requirement) -> String {
        let typeId = requirement.key.typeId
        let keyedRegistrations = findKeyedRegistrations(for: typeId)
        let hasNonKeyed = hasNonKeyedRegistration(for: typeId)
        
        var message = requirement.description
        
        // Build list of available registrations
        var availableRegistrations: [String] = []
        
        if hasNonKeyed {
            availableRegistrations.append("(no key)")
        }
        
        availableRegistrations.append(contentsOf: keyedRegistrations)
        
        if !availableRegistrations.isEmpty {
            let registrations = availableRegistrations.joined(separator: ", ")
            message += ". Available registrations: \(registrations)"
        }
        
        return message
    }
    
    // MARK: - Resolution (Public)
    
    public func resolve<T>(_ type: T.Type) throws -> T {
        let key = RegistrationKey(type: type)
        return try resolve(key: key, type: type, keyDescription: nil)
    }
    
    public func resolve<T, Key: Hashable>(_ type: T.Type, key: Key) throws -> T {
        let registrationKey = RegistrationKey(type: type, key: key)
        return try resolve(key: registrationKey, type: type, keyDescription: "\(String(describing: Key.self)).\(key)")
    }
    
    // MARK: - Resolution (Internal)
    
    private func resolve<T>(key: RegistrationKey, type: T.Type, keyDescription: String?) throws -> T {
        // 1. Check scope cache. This allows scoped dependencies to override singletons.
        if let cachedInstance = scopedCache.withLock({ $0[key] }) {
            if let instance = cachedInstance as? T {
                return instance
            }
        }
        
        // 2. Resolve from factories (local or parent).
        if let instance = resolveFromFactories(key: key) as? T {
            return instance
        }
        
        // 3. Not found.
        throw DependencyError.resolutionFailed(buildResolutionErrorMessage(for: type, requestedKey: keyDescription))
    }
    
    private func resolveFromFactories(key: RegistrationKey) -> Any? {
        // Check local transient factories first
        if let factory = factories.withLock({ $0[key] }) {
            return factory(self)
        }
        
        // Check local scoped factories
        if let factory = scopedFactories.withLock({ $0[key] }) {
            let instance = factory(self)
            scopedCache.withLock { $0[key] = instance }
            return instance
        }
        
        // Walk up parent chain
        return parent?.resolve(key)
    }
    
    private func buildResolutionErrorMessage<T>(for type: T.Type, requestedKey: String?) -> String {
        let typeId = ObjectIdentifier(type)
        let keyedRegistrations = findKeyedRegistrations(for: typeId)
        let hasNonKeyed = hasNonKeyedRegistration(for: typeId)
        
        let keyDescription = requestedKey ?? "nil"
        var message = "No registration found for \(type) (key: \(keyDescription))."
        
        var available: [String] = []
        if hasNonKeyed { available.append("\(type) (no key)") }
        available.append(contentsOf: keyedRegistrations)
        
        if !available.isEmpty {
            let count = available.count
            message += " However, there \(count == 1 ? "is" : "are") \(count) registration\(count == 1 ? "" : "s") for \(type): \(available.joined(separator: ", "))"
        }
        
        return message
    }
    
    // MARK: - Diagnostics
    
    public func diagnose() -> String {
        diagnose(level: 0)
    }
    
    fileprivate func diagnose(level: Int) -> String {
        var output = ""
        let indent = String(repeating: "  ", count: level)
        
        if let parent = parent {
            output += parent.diagnose(level: level)
        }
        
        let markerName = String(describing: Marker.self)
        output += "\n\(indent)▶︎ \(markerName) Container\n"
        
        let allMetadata = metadata.withLock { $0.sorted { $0.value.line < $1.value.line } }
        
        for (_, meta) in allMetadata {
            let fileName = URL(fileURLWithPath: meta.file).lastPathComponent
            let keyPart = meta.keyDescription.map { "(key: \($0)) " } ?? ""
            output += "\(indent)  ├─ \(meta.scope.rawValue): \(meta.typeDescription) \(keyPart)@ \(fileName):\(meta.line)\n"
        }
        
        return output
    }
    
    // MARK: - Container Copying
    
    private func copy<ChildMarker>() -> DependencyContainer<ChildMarker> {
        DependencyContainer<ChildMarker>(
            parent: AnyDependencyContainer(self),
            metadata: self.metadata.copy(),
            inputStore: self.inputStore // Shared by reference - inputs flow to children
        )
    }
    
    /// Creates a new child container with a new, nested scope.
    public func newScope() -> DependencyContainer<Marker> {
        copy()
    }
    
    // MARK: - Internal Helpers
    
    fileprivate func resolveErased(key: RegistrationKey) -> Any? {
        resolveFromFactories(key: key)
    }
    
    fileprivate func canResolveErased(key: RegistrationKey) -> Bool {
        if factories.withLock({ $0[key] != nil }) { return true }
        if scopedFactories.withLock({ $0[key] != nil }) { return true }
        return parent?.canResolve(key) ?? false
    }
    
    fileprivate func findKeyedRegistrations(for typeId: ObjectIdentifier) -> [String] {
        var descriptions: [String] = []
        metadata.withLock { metadata in
            for (key, meta) in metadata {
                if key.typeId == typeId && key.isKeyed, let desc = meta.keyDescription {
                    descriptions.append(desc)
                }
            }
        }
        if let parent {
            descriptions.append(contentsOf: parent.findKeyedRegistrations(for: typeId))
        }
        return descriptions
    }
    
    fileprivate func hasNonKeyedRegistration(for typeId: ObjectIdentifier) -> Bool {
        let hasLocal = factories.withLock { $0.keys.contains { $0.typeId == typeId && !$0.isKeyed } } ||
        scopedFactories.withLock { $0.keys.contains { $0.typeId == typeId && !$0.isKeyed } }
        
        if hasLocal { return true }
        return parent?.hasNonKeyedRegistration(for: typeId) ?? false
    }
}

// MARK: - App Root Marker

/// Marker type for the root application container.
public enum AppRoot {}
