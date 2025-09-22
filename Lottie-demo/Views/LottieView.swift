//
//  LottieView.swift
//  Lottie-demo
//
//  A tiny SwiftUI wrapper around Lottie 4's AnimationView.
//

import SwiftUI
import Lottie

struct LottieView: UIViewRepresentable {
    let name: String
    var loopMode: LottieLoopMode = .loop
    var contentMode: UIView.ContentMode = .scaleAspectFit

    class Coordinator {
        var loadedName: String?
        weak var animationView: LottieAnimationView?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    private var resourceName: String {
        if name.hasSuffix(".json") { return String(name.dropLast(5)) }
        return name
    }

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.clipsToBounds = true

        let animationView = LottieAnimationView()
        animationView.translatesAutoresizingMaskIntoConstraints = false
        animationView.contentMode = contentMode
        animationView.loopMode = loopMode
        animationView.backgroundBehavior = .pauseAndRestore
        container.addSubview(animationView)

        NSLayoutConstraint.activate([
            animationView.topAnchor.constraint(equalTo: container.topAnchor),
            animationView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            animationView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            animationView.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])

        animationView.animation = LottieAnimation.named(resourceName)
        animationView.play()

        context.coordinator.loadedName = resourceName
        context.coordinator.animationView = animationView
        return container
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        guard let animationView = context.coordinator.animationView else { return }
        if context.coordinator.loadedName != resourceName {
            animationView.animation = LottieAnimation.named(resourceName)
            context.coordinator.loadedName = resourceName
            animationView.play()
        }
        animationView.loopMode = loopMode
        animationView.contentMode = contentMode
    }
}


