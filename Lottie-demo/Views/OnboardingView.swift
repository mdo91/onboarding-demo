//
//  OnboardingView.swift
//  Lottie-demo
//

import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
}

struct ProgressBar: View {
    let progress: Double // 0.0 - 1.0

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.gray.opacity(0.25))
                    .frame(height: 6)
                Capsule()
                    .fill(Color.accentColor)
                    .frame(width: proxy.size.width * max(0, min(1, progress)), height: 6)
            }
        }
        .frame(height: 6)
    }
}

struct OnboardingView: View {
    // Two sections: 0) welcome, 1) check-in configuration
    private let pages: [OnboardingPage] = [
        .init(title: "welcome to brainrot", subtitle: "it's time to regain control of your screen time"),
        .init(title: "Check-in Configuration", subtitle: "Set up your morning reminder for task check-in routine")
    ]

    @State private var index: Int = 0

    var body: some View {
        let total = Double(pages.count)
        let progress = (Double(index) + 1) / total

        VStack {
            // Top bar with back and progress
            HStack(alignment: .center, spacing: 12) {
                Button(action: { if index > 0 { index -= 1 } }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                }
                .opacity(index == 0 ? 0 : 1)
                .tint(Color.gray)
                .animation(.easeInOut(duration: 0.2), value: index)

                ProgressBar(progress: max(0, min(1, progress)))
                    .frame(height: 6)
                    .animation(.easeInOut, value: progress)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

           // Spacer(minLength: 0)

            // Section content
            if index == 0 {
                // Zofo character animation using provided file name
                LottieView(name: "zofoanimation.json", loopMode: .autoReverse)
                    .frame(width: 200, height: 200)
                    .clipped()
                    .padding(.top, 10)
            } else if index == 1 {
                CheckInConfigurationView()
                    .padding(.horizontal, 20)
            }

          //  Spacer(minLength: 0)

            // Headline + subtitle (shown on both pages)
            VStack(spacing: 12) {
                Text(pages[index].title)
                    .font(.system(size: index == 1 ? 32 : 34, weight: .bold))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.primary)
                Text(pages[index].subtitle)
                    .font(.system(size: 18))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 24)

            Spacer()

            Button(action: {
                if index < pages.count - 1 {
                    withAnimation(.easeInOut) { index += 1 }
                } else {
                    // finished onboarding; you can persist a flag here
                }
            }) {
                Text(index == pages.count - 1 ? "get started" : "continue")
                    .font(.system(size: 20, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(
                        LinearGradient(
                            colors: [Color.accentColor, Color.accentColor.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 40)
        }
        .background(Color(UIColor.white))
        .ignoresSafeArea(edges: .bottom)
    }
}

#Preview {
    OnboardingView()
}


