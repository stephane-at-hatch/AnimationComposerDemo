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
        self.appDependencies = RootDependencyBuilder.buildChild(AppDependencies.self)
    }

    var body: some Scene {
        WindowGroup {
            ContentView(appDependencies: appDependencies)
        }
    }
}
