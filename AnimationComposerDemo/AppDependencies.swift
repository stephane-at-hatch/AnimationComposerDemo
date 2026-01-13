//
//  AppDependencies.swift
//  AppDependencies
//
//  Created by Stephane Magne
//

import ModularDependencyContainer

@DependencyRequirements([])
public struct AppDependencies: DependencyRequirements {
    public static func registerDependencies(in builder: inout DependencyBuilder<Self>) {}
}
