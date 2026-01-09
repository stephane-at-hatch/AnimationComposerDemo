//
//  ContentView.swift
//  AppDependencies
//
//  Created by Stephane Magne
//

import AppCoordinator
import ModularDependencyContainer
import SwiftUI

struct ContentView: View {

    let viewModel: AppCoordinatorViewModel

    init(
        appDependencies: AppDependencies
    ) {
        let appCoordinatorDependencies = appDependencies.buildChild(AppCoordinator.Dependencies.self)
        let appCoordinatorBuilder = AppCoordinator.liveBuilder(dependencies: appCoordinatorDependencies)
        self.viewModel = AppCoordinatorViewModel(destinationBuilder: appCoordinatorBuilder)
    }

    var body: some View {
        VStack {
            AppCoordinatorRootView(viewModel: viewModel)
        }
    }
}

#Preview {
    let container = DependencyContainer<AppRoot>()
    ContentView(appDependencies: container.buildChild(AppDependencies.self))
}
