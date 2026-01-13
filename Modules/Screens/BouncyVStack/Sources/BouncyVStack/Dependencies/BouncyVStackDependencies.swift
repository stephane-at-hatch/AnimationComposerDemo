import ModularDependencyContainer

extension BouncyVStack {
    @DependencyRequirements([])
    public struct Dependencies: DependencyRequirements {
        public static func registerDependencies(in builder: inout DependencyBuilder<Self>) {}
    }
}
