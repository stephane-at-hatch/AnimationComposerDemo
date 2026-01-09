//
//  AnimationComposerDemoApp.swift
//  AppDependencies
//
//  Created by Stephane Magne
//

import ModularDependencyContainer
import SwiftUI

@main
struct AnimationComposerDemoApp: App {

    let appDependencies: AppDependencies

    init() {
        let dependencyContainer = DependencyContainer<AppRoot>()
        self.appDependencies = dependencyContainer.buildChild(AppDependencies.self)
    }

    var body: some Scene {
        WindowGroup {
            ContentView(appDependencies: appDependencies)
        }
    }
}
