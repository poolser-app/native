import AppIntents
import PoolserKit

/// The widget's refresh button. Compiled into the app as well, because only the app loads
/// positions: the system runs it there, launching the app in the background when needed.
struct RefreshPortfolioIntent: AppIntent {
    static let title: LocalizedStringResource = "Refresh portfolio"
    static let description = IntentDescription("Loads your positions again and updates the widget.")
    static let isDiscoverable = false

    @available(iOS 27.0, *)
    static var allowedExecutionTargets: IntentExecutionTargets { .main }

    /// Registered by the app at launch.
    @Dependency private var service: UniswapService

    func perform() async throws -> some IntentResult {
        await service.refreshForWidget()
        // The system reloads the tapped widget once this returns.
        return .result()
    }
}

/// Before iOS 27 this conformance is what moves the intent out of the widget's process. It never
/// asks to continue in the foreground.
@available(iOSApplicationExtension, unavailable)
extension RefreshPortfolioIntent: ForegroundContinuableIntent {}
