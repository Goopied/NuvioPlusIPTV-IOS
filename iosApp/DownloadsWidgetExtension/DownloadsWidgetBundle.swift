import WidgetKit
import SwiftUI

@main
enum DownloadsWidgetEntryPoint {
    static func main() {
        #if canImport(ActivityKit) && os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOSApplicationExtension 16.1, *) {
            DownloadsLiveActivityWidgetBundle.main()
            return
        }
        #endif
        LegacyDownloadsWidgetBundle.main()
    }
}

#if canImport(ActivityKit) && os(iOS) && !targetEnvironment(macCatalyst)
@available(iOSApplicationExtension 16.1, *)
struct DownloadsLiveActivityWidgetBundle: WidgetBundle {
    var body: some Widget {
        DownloadsLiveActivityWidget()
    }
}
#endif

struct LegacyDownloadsWidgetBundle: WidgetBundle {
    var body: some Widget {
        LegacyDownloadsPlaceholderWidget()
    }
}

private struct LegacyDownloadsPlaceholderEntry: TimelineEntry {
    let date: Date
}

private struct LegacyDownloadsPlaceholderProvider: TimelineProvider {
    func placeholder(in context: Context) -> LegacyDownloadsPlaceholderEntry {
        LegacyDownloadsPlaceholderEntry(date: Date())
    }

    func getSnapshot(in context: Context, completion: @escaping (LegacyDownloadsPlaceholderEntry) -> Void) {
        completion(LegacyDownloadsPlaceholderEntry(date: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LegacyDownloadsPlaceholderEntry>) -> Void) {
        completion(Timeline(entries: [LegacyDownloadsPlaceholderEntry(date: Date())], policy: .never))
    }
}

private struct LegacyDownloadsPlaceholderWidget: Widget {
    let kind: String = "DownloadsPlaceholder"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LegacyDownloadsPlaceholderProvider()) { _ in
            Text("Live Activities require iOS 16.1 or later.")
                .font(.caption)
                .padding()
        }
        .configurationDisplayName("Downloads")
        .description("Download progress Live Activities require iOS 16.1 or later.")
        .supportedFamilies([])
    }
}
