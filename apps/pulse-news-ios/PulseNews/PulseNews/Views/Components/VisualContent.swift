import SwiftUI
import MapKit

/// Renders visual content for a card based on its visual type
struct VisualContent: View {
    let visual: Visual
    let topicColor: Color
    let compact: Bool

    var body: some View {
        switch visual {
        case .stat(let config):
            StatVisualView(config: config, topicColor: topicColor, compact: compact)
        case .chart(let config):
            ChartVisualView(config: config, topicColor: topicColor)
        case .infographic(let config):
            InfographicVisualView(config: config, topicColor: topicColor, compact: compact)
        case .map(let config):
            MapVisualView(config: config, compact: compact)
        }
    }
}

// MARK: - Stat Visual

struct StatVisualView: View {
    let config: Visual.StatConfig
    let topicColor: Color
    let compact: Bool

    private var accentColor: Color {
        if let hex = config.accentColor { return Color(hex: hex) }
        return topicColor
    }

    var body: some View {
        VStack(spacing: compact ? 8 : 14) {
            // Trend icon
            Image(systemName: trendIcon)
                .font(compact ? .title2 : .title)
                .foregroundStyle(trendColor)

            // Big number
            Text(config.bigNumber)
                .font(.system(size: compact ? 42 : 56, weight: .black, design: .rounded))
                .foregroundStyle(accentColor)

            // Label
            Text(config.label)
                .font(compact ? .caption.weight(.medium) : .subheadline.weight(.medium))
                .foregroundStyle(Color(hex: "#a1a1aa"))

            // Sublabel
            if let sublabel = config.sublabel {
                Text(sublabel)
                    .font(.caption2)
                    .foregroundStyle(Color(hex: "#71717a"))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var trendIcon: String {
        switch config.trend {
        case "up": return "arrow.up.right"
        case "down": return "arrow.down.right"
        default: return "minus"
        }
    }

    private var trendColor: Color {
        switch config.trend {
        case "up": return Color(hex: "#34d399")
        case "down": return Color(hex: "#f87171")
        default: return Color(hex: "#a1a1aa")
        }
    }
}

// MARK: - Chart Visual

struct ChartVisualView: View {
    let config: Visual.ChartConfig
    let topicColor: Color

    private var accentColor: Color {
        if let hex = config.accentColor { return Color(hex: hex) }
        return topicColor
    }

    var body: some View {
        Group {
            switch config.chartType {
            case .bar:
                BarChartView(data: config.data, accentColor: accentColor)
            case .area:
                AreaChartView(data: config.data, accentColor: accentColor)
            case .line:
                LineChartView(data: config.data, accentColor: accentColor)
            case .donut:
                DonutChartView(data: config.data, accentColor: accentColor)
            }
        }
    }
}

// MARK: - Infographic Visual

struct InfographicVisualView: View {
    let config: Visual.InfographicConfig
    let topicColor: Color
    let compact: Bool

    private var accentColor: Color {
        if let hex = config.accentColor { return Color(hex: hex) }
        return topicColor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 8 : 12) {
            if let title = config.title {
                Text(title)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
            }

            switch config.layout {
            case .comparison:
                comparisonLayout
            case .features:
                featuresLayout
            case .timeline:
                timelineLayout
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var comparisonLayout: some View {
        HStack(spacing: 12) {
            ForEach(config.items) { item in
                VStack(spacing: 6) {
                    Text(item.icon)
                        .font(.title3)
                    Text(item.label)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color(hex: "#a1a1aa"))
                    Text(item.value)
                        .font(.system(size: compact ? 14 : 18, weight: .bold, design: .rounded))
                        .foregroundStyle(item.highlight == true ? accentColor : .white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(0.05))
                )
            }
        }
    }

    private var featuresLayout: some View {
        VStack(spacing: compact ? 6 : 10) {
            ForEach(config.items) { item in
                HStack(spacing: 10) {
                    Text(item.icon)
                        .font(.caption)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                        Text(item.value)
                            .font(.caption2)
                            .foregroundStyle(Color(hex: "#a1a1aa"))
                    }
                    Spacer()
                    if item.highlight == true {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(accentColor)
                            .font(.caption)
                    }
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.04))
                )
            }
        }
    }

    private var timelineLayout: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(config.items.enumerated()), id: \.element.id) { index, item in
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 0) {
                        Circle()
                            .fill(accentColor)
                            .frame(width: 8, height: 8)
                        if index < config.items.count - 1 {
                            Rectangle()
                                .fill(accentColor.opacity(0.3))
                                .frame(width: 1)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    .frame(width: 8)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.label)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                        Text(item.value)
                            .font(.caption2)
                            .foregroundStyle(Color(hex: "#a1a1aa"))
                    }
                    .padding(.bottom, 12)
                }
            }
        }
    }
}

// MARK: - Map Visual

struct MapVisualView: View {
    let config: Visual.MapConfig
    let compact: Bool

    var body: some View {
        let center = CLLocationCoordinate2D(
            latitude: config.center[0],
            longitude: config.center[1]
        )

        Map {
            ForEach(config.markers) { marker in
                Annotation(marker.label, coordinate: CLLocationCoordinate2D(
                    latitude: marker.lat,
                    longitude: marker.lng
                )) {
                    VStack(spacing: 2) {
                        Circle()
                            .fill(marker.color != nil ? Color(hex: marker.color!) : .red)
                            .frame(width: 8, height: 8)
                        if !compact {
                            Text(marker.label)
                                .font(.system(size: 8, weight: .medium))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                    }
                }
            }
        }
        .mapStyle(.imagery(elevation: .flat))
        .mapCameraPosition(.constant(.region(MKCoordinateRegion(
            center: center,
            span: MKCoordinateSpan(
                latitudeDelta: Double(config.zoom),
                longitudeDelta: Double(config.zoom)
            )
        ))))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .allowsHitTesting(!compact)
    }
}
