import SwiftUI

extension Color {
    static let amber = Color(red: 1, green: 0.66, blue: 0.30)
    static let night = Color(red: 0.05, green: 0.025, blue: 0.07)
}

struct WeekRow: View {
    let days: [Day]
    let lit: Range<Date>
    let choose: (Day) -> Void

    var body: some View {
        let most = days.map(\.updates).max() ?? 0
        ZStack(alignment: .top) {
            Rectangle().fill(.white.opacity(0.14)).frame(height: 1).padding(.top, DayButton.sky / 2)
            HStack(spacing: 0) {
                ForEach(days) { day in
                    DayButton(day: day, most: most, isLit: lit.contains(day.start)) { choose(day) }
                }
            }
        }
    }
}

private struct DayButton: View {
    static let sky = 36.0
    let day: Day
    let most: Int
    let isLit: Bool
    let action: () -> Void
    @State private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                mark.frame(height: Self.sky)
                Text(day.start.formatted(.dateTime.weekday(.narrow)))
                    .font(.system(size: 11, weight: isLit ? .bold : .medium))
                    .foregroundStyle(.white.opacity(isLit || isHovered ? 1 : 0.6))
            }
            .frame(maxWidth: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .animation(.easeOut(duration: 0.15), value: isLit)
        .animation(.easeOut(duration: 0.15), value: isHovered)
        .help(label)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isLit ? .isSelected : [])
    }

    @ViewBuilder private var mark: some View {
        if day.updates > 0 {
            Sun(radius: radius, isLit: isLit)
                .opacity(isLit ? 1 : isHovered ? 0.8 : 0.5)
                .background { Circle().fill(Color.night).padding(1) }
                .animation(reduceMotion ? nil : .timingCurve(0.16, 1, 0.3, 1, duration: 0.7), value: radius)
        } else {
            Circle()
                .strokeBorder(.white.opacity(isLit || isHovered ? 0.95 : 0.4), lineWidth: 1.5)
                .background(Color.night, in: .circle)
                .frame(width: isLit ? 12 : 8, height: isLit ? 12 : 8)
        }
    }

    private var radius: Double { 5 + 11 * (Double(day.updates) / Double(max(most, 8))).squareRoot() }

    private var label: String {
        let date = day.start.formatted(.dateTime.weekday(.wide).day().month(.wide))
        return "\(date), \(day.updates == 0 ? "no updates" : day.updates == 1 ? "1 update" : "\(day.updates) updates")"
    }
}

private struct Sun: View {
    let radius: Double
    let isLit: Bool

    var body: some View {
        Circle()
            .fill(LinearGradient(
                colors: [Color(red: 1, green: 0.80, blue: 0.36), Color(red: 1, green: 0.50, blue: 0.16), Color(red: 1, green: 0.33, blue: 0.17)],
                startPoint: .top, endPoint: .bottom
            ))
            .frame(width: radius * 2, height: radius * 2)
            .background {
                RadialGradient(
                    colors: [Color(red: 1, green: 0.38, blue: 0.14).opacity(0.5), .clear],
                    center: .center, startRadius: radius * 0.7, endRadius: radius * 2.4
                )
                .frame(width: radius * 5, height: radius * 5)
                .opacity(isLit ? 1 : 0)
                .allowsHitTesting(false)
            }
    }
}
