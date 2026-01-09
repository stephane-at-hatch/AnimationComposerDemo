//
//  Depndencies.swift
//  Modules
//
//  Created by Stephane Magne
//

public protocol DependencyRequirements: Sendable {
    init(_ container: DependencyContainer<Self>)
    var requirements: [Requirement] { get }
    var inputRequirements: [InputRequirement] { get }
    func registerDependencies(in container: DependencyContainer<Self>)
}

// MARK: - Default Implementation

public extension DependencyRequirements {
    /// Default implementation returns empty array for modules that don't need inputs
    var inputRequirements: [InputRequirement] { [] }
}
