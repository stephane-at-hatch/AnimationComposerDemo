import ModularDependencyContainer

extension AnimationExamples {
    @DependencyRequirements([])
    public struct Dependencies: DependencyRequirements {
        public static func registerDependencies(in builder: inout DependencyBuilder<Self>) {}
    }
}
