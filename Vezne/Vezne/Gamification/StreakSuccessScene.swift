//
//  StreakSuccessScene.swift
//  Vezne
//
//  Created by Hatice Cigdem Karaca on 03.03.2026.
//

import SpriteKit
import UIKit

/// High-polish success scene with rotating rings and gold burst particles.
final class StreakSuccessScene: SKScene {

    private var hasStarted = false

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        guard !hasStarted else { return }
        hasStarted = true
        buildScene()
    }

    private var centerPoint: CGPoint {
        CGPoint(x: size.width / 2, y: size.height / 2)
    }

    private func buildScene() {
        addChild(makeMedalCore())
        addChild(makeRotatingRing(radius: 58, lineWidth: 2.0, alpha: 0.85, duration: 6.0, clockwise: true))
        addChild(makeRotatingRing(radius: 74, lineWidth: 1.4, alpha: 0.62, duration: 8.5, clockwise: false))
        addChild(makeGlowAura())
        triggerGoldBurst()
        startSparkleLoop()
    }

    private func makeMedalCore() -> SKNode {
        let root = SKNode()
        root.position = centerPoint

        let outer = SKShapeNode(circleOfRadius: 34)
        outer.fillColor = UIColor.systemBlue.withAlphaComponent(0.28)
        outer.strokeColor = UIColor.systemCyan.withAlphaComponent(0.95)
        outer.lineWidth = 2
        outer.glowWidth = 10
        root.addChild(outer)

        let inner = SKShapeNode(circleOfRadius: 24)
        inner.fillColor = UIColor.systemIndigo.withAlphaComponent(0.45)
        inner.strokeColor = UIColor.white.withAlphaComponent(0.35)
        inner.lineWidth = 1.2
        inner.glowWidth = 6
        root.addChild(inner)

        if let image = UIImage(systemName: "rosette")?.withTintColor(.white, renderingMode: .alwaysOriginal) {
            let icon = SKSpriteNode(texture: SKTexture(image: image))
            icon.size = CGSize(width: 26, height: 26)
            root.addChild(icon)
        }

        let pulse = SKAction.sequence([
            .group([.scale(to: 1.08, duration: 0.5), .fadeAlpha(to: 0.9, duration: 0.5)]),
            .group([.scale(to: 1.0, duration: 0.5), .fadeAlpha(to: 1.0, duration: 0.5)])
        ])
        root.run(.repeatForever(pulse))

        return root
    }

    private func makeRotatingRing(
        radius: CGFloat,
        lineWidth: CGFloat,
        alpha: CGFloat,
        duration: TimeInterval,
        clockwise: Bool
    ) -> SKNode {
        let ring = SKShapeNode(circleOfRadius: radius)
        ring.position = centerPoint
        ring.fillColor = .clear
        ring.strokeColor = UIColor.systemCyan.withAlphaComponent(alpha)
        ring.lineWidth = lineWidth
        ring.glowWidth = 8

        let angle: CGFloat = clockwise ? (.pi * 2) : (-.pi * 2)
        let rotate = SKAction.rotate(byAngle: angle, duration: duration)
        ring.run(.repeatForever(rotate))

        let breathe = SKAction.sequence([
            .fadeAlpha(to: alpha * 0.55, duration: 0.8),
            .fadeAlpha(to: alpha, duration: 0.8)
        ])
        ring.run(.repeatForever(breathe))
        return ring
    }

    private func makeGlowAura() -> SKNode {
        let aura = SKShapeNode(circleOfRadius: 94)
        aura.position = centerPoint
        aura.fillColor = UIColor.systemTeal.withAlphaComponent(0.08)
        aura.strokeColor = .clear
        aura.glowWidth = 26

        let breathe = SKAction.sequence([
            .group([.scale(to: 1.06, duration: 0.9), .fadeAlpha(to: 0.5, duration: 0.9)]),
            .group([.scale(to: 0.95, duration: 0.9), .fadeAlpha(to: 0.95, duration: 0.9)])
        ])
        aura.run(.repeatForever(breathe))
        return aura
    }

    /// Gold particles should visibly trigger on scene show.
    private func triggerGoldBurst() {
        let emitter = SKEmitterNode()
        emitter.position = centerPoint
        emitter.particleTexture = SKTexture(image: particleImage(color: .systemYellow, size: 8))
        emitter.particleBirthRate = 450
        emitter.numParticlesToEmit = 170
        emitter.particleLifetime = 1.0
        emitter.particleLifetimeRange = 0.3
        emitter.particleSpeed = 155
        emitter.particleSpeedRange = 90
        emitter.emissionAngleRange = .pi * 2
        emitter.particleScale = 0.38
        emitter.particleScaleRange = 0.24
        emitter.particleScaleSpeed = -0.2
        emitter.particleAlpha = 0.95
        emitter.particleAlphaSpeed = -1.0
        emitter.particleColor = .systemYellow
        emitter.particleColorBlendFactor = 1.0
        emitter.zPosition = 40
        addChild(emitter)
        emitter.run(.sequence([.wait(forDuration: 1.4), .removeFromParent()]))
    }

    private func startSparkleLoop() {
        let loop = SKAction.sequence([
            .wait(forDuration: 0.65),
            .run { [weak self] in
                self?.emitSparklePulse()
            }
        ])
        run(.repeatForever(loop))
    }

    private func emitSparklePulse() {
        let sparkle = SKEmitterNode()
        sparkle.position = centerPoint
        sparkle.particleTexture = SKTexture(image: particleImage(color: .white, size: 5))
        sparkle.particleBirthRate = 110
        sparkle.numParticlesToEmit = 34
        sparkle.particleLifetime = 0.85
        sparkle.particleLifetimeRange = 0.2
        sparkle.particleSpeed = 85
        sparkle.particleSpeedRange = 40
        sparkle.emissionAngleRange = .pi * 2
        sparkle.particleScale = 0.23
        sparkle.particleScaleRange = 0.16
        sparkle.particleAlpha = 0.8
        sparkle.particleAlphaSpeed = -0.9
        sparkle.particleColorBlendFactor = 1.0
        sparkle.particleColor = .systemCyan
        sparkle.zPosition = 35
        addChild(sparkle)
        sparkle.run(.sequence([.wait(forDuration: 1.0), .removeFromParent()]))
    }

    private func particleImage(color: UIColor, size: CGFloat) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        return renderer.image { ctx in
            let rect = CGRect(origin: .zero, size: CGSize(width: size, height: size))
            ctx.cgContext.setFillColor(color.cgColor)
            ctx.cgContext.fillEllipse(in: rect)
        }
    }
}
