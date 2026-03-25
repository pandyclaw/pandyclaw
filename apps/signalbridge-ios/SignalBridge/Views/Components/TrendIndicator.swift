import SwiftUI

struct TrendIndicator: View {
    let trend: OddsTrend

    var body: some View {
        Image(systemName: trend.icon)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(Theme.trendColor(trend))
    }
}
